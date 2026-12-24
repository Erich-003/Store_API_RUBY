# frozen_string_literal: true

require './test/test_helper'

class TestAds < TestRoute
  def setup
    @user = register_user
    @token = @user.dig('data', 'token')
    @category_id = database[:categories].first[:category_id]
    @town_id = database[:towns].first[:town_id]
  end

  def test_add_ad
    post '/api/v1/ads', ad_payload.to_json, json_headers(@token)
    assert_equal 201, last_response.status
    assert_equal 'success', last_response_json['status']
    refute_nil last_response_json.dig('data', 'ad_id')
  end

  def test_show_all_ads
    create_ad
    get '/api/v1/ads', {}, json_headers(@token)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
    refute_empty last_response_json['data']
    assert last_response_json['data'].first.key?('miniature')
  end

  def test_price_filters
    create_ad(price: 20)
    create_ad(name: 'telefono caro', price: 80)
    get '/api/v1/ads', { min_price: 50, max_price: 90 }, json_headers(@token)
    prices = last_response_json['data'].map { |ad| ad['price'] }
    assert prices.all? { |price| price >= 50 && price <= 90 }
    refute_includes prices, 20.0
  end

  def test_search_ad
    ad_id = create_ad
    get "/api/v1/ads/#{ad_id}", {}, json_headers(@token)
    assert_equal 200, last_response.status
    assert_equal ad_id, last_response_json.dig('data', 'id')
    assert last_response_json['data'].key?('miniature')
  end

  def test_search_ad_by_category
    create_ad
    get '/api/v1/ads', { category_id: @category_id }, json_headers(@token)
    assert_equal 200, last_response.status
    refute_empty last_response_json['data']
  end

  def test_empty_ad_create_returns_validation_error
    post '/api/v1/ads', {}.to_json, json_headers(@token)
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
  end

  def test_empty_ad_update_returns_validation_error
    ad_id = create_ad
    patch "/api/v1/ads/#{ad_id}", {}.to_json, json_headers(@token)
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
  end

  def test_filter_ads_by_province
    other_town = database[:towns].exclude(state_id: database[:towns].where(town_id: @town_id).get(:state_id)).first
    local_id = create_ad(name: 'anuncio provincia local')
    other_id = create_ad(name: 'anuncio otra provincia', town_id: other_town[:town_id])
    state_id = database[:towns].where(town_id: @town_id).get(:state_id)

    get '/api/v1/ads', { state_id: state_id }, json_headers(@token)
    assert_equal 200, last_response.status
    ids = last_response_json['data'].map { |ad| ad['id'] }
    assert_includes ids, local_id
    refute_includes ids, other_id
  end

  def test_update_ad_without_images_keeps_pictures
    ad_id = create_ad(images: [TEST_PNG_BASE64])
    patch "/api/v1/ads/#{ad_id}", ad_payload(name: 'laptop nueva').to_json, json_headers(@token)
    assert_equal 200, last_response.status

    get "/api/v1/ads/#{ad_id}", {}, json_headers(@token)
    assert_equal 1, last_response_json.dig('data', 'pictures').size
  end

  def test_update_ad_with_empty_images_deletes_pictures
    ad_id = create_ad(images: [TEST_PNG_BASE64])
    patch "/api/v1/ads/#{ad_id}", ad_payload.merge(images: []).to_json, json_headers(@token)
    assert_equal 200, last_response.status

    get "/api/v1/ads/#{ad_id}", {}, json_headers(@token)
    assert_equal 0, last_response_json.dig('data', 'pictures').size
  end

  def test_delete_ad
    ad_id = create_ad
    delete "/api/v1/ads/#{ad_id}", {}, json_headers(@token)
    assert_equal 200, last_response.status
  end

  def test_user_cannot_update_another_users_ad
    ad_id = create_ad
    other = register_user(phone: '555999888', email: 'otheruser@gmail.com')
    patch "/api/v1/ads/#{ad_id}", ad_payload(name: 'hacked ad').to_json, json_headers(other.dig('data', 'token'))
    assert_equal 403, last_response.status
  end

  def test_rejects_invalid_image
    post '/api/v1/ads', ad_payload(images: ['not-an-image']).to_json, json_headers(@token)
    assert_equal 400, last_response.status
  end

  private

  def ad_payload(overrides = {})
    {
      name: 'laptop usada',
      price: 25,
      description: 'Laptop en buen estado para trabajar',
      status: 'Se vende',
      category_id: @category_id,
      town_id: @town_id
    }.merge(overrides)
  end

  def create_ad(overrides = {})
    post '/api/v1/ads', ad_payload(overrides).to_json, json_headers(@token)
    last_response_json.dig('data', 'ad_id')
  end
end
