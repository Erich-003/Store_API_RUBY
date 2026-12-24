# frozen_string_literal: true

require './test/test_helper'

class TestPublicCatalog < TestRoute
  def setup
    @owner = register_user
    @owner_token = @owner.dig('data', 'token')
    @owner_id = @owner.dig('data', 'user_id')
    @category_id = database[:categories].order(:category_id).first[:category_id]
    @town_id = database[:towns].order(:town_id).first[:town_id]
    @state_id = database[:towns].where(town_id: @town_id).first[:state_id]
  end

  def test_anonymous_can_list_search_and_open_ads
    ad_id = create_owner_ad(name: 'catalogo publico', price: 40)

    get '/api/v1/ads'
    assert_equal 200, last_response.status
    ids = last_response_json['data'].map { |ad| ad['id'] }
    assert_includes ids, ad_id

    get '/api/v1/ads', { min_price: 35, max_price: 45, page: 1, per_page: 10 }
    assert_equal 200, last_response.status
    prices = last_response_json['data'].map { |ad| ad['price'] }
    assert prices.all? { |price| price >= 35 && price <= 45 }
    assert_includes last_response_json['data'].map { |ad| ad['id'] }, ad_id

    other_town = database[:towns].exclude(state_id: @state_id).first
    other_id = create_owner_ad(name: 'otra provincia publica', town_id: other_town[:town_id])
    get '/api/v1/ads', { state_id: @state_id }
    assert_equal 200, last_response.status
    province_ids = last_response_json['data'].map { |ad| ad['id'] }
    assert_includes province_ids, ad_id
    refute_includes province_ids, other_id

    get '/api/v1/ads/search', { name: 'catalogo' }
    assert_equal 200, last_response.status
    assert_includes last_response_json['data'].map { |ad| ad['name'] }, 'catalogo publico'

    get "/api/v1/ads/#{ad_id}"
    assert_equal 200, last_response.status
    assert_equal 'catalogo publico', last_response_json.dig('data', 'name')
    assert_equal '555123456', last_response_json.dig('data', 'contact', 'phone')
    refute_includes last_response.body, 'password_hash'
    refute last_response_json.dig('data', 'contact').key?('roll')
    refute last_response_json.dig('data', 'contact').key?('active')
  end

  def test_anonymous_can_read_ad_pictures
    ad_id = create_owner_ad
    post '/api/v1/pictures', { base64: TEST_PNG_BASE64, ad_id: ad_id }.to_json, json_headers(@owner_token)
    assert_equal 201, last_response.status
    picture_id = last_response_json['data']

    get '/api/v1/pictures', { ad_id: ad_id }
    assert_equal 200, last_response.status
    refute_empty last_response_json['data']

    get '/api/v1/pictures', { picture_id: picture_id }
    assert_equal 200, last_response.status
    assert_equal picture_id, last_response_json.dig('data', 'picture_id')
  end

  def test_anonymous_can_read_active_filter_lists
    get '/api/v1/categories/show_all'
    assert_equal 200, last_response.status
    refute_empty last_response_json['data']
    assert last_response_json['data'].all? { |category| category['active'] }

    get '/api/v1/categories', { category_id: @category_id }
    assert_equal 200, last_response.status
    assert_equal @category_id, last_response_json.dig('data', 'category_id')

    get '/api/v1/categories/sub', { category_id: @category_id }
    assert_equal 200, last_response.status

    get '/api/v1/states'
    assert_equal 200, last_response.status
    refute_empty last_response_json['data']

    get '/api/v1/states/id', { state_id: @state_id }
    assert_equal 200, last_response.status
    assert_equal @state_id, last_response_json.dig('data', 'id')

    get '/api/v1/towns/state', { state_id: @state_id }
    assert_equal 200, last_response.status
    refute_empty last_response_json['data']

    get '/api/v1/towns/town', { town_id: @town_id }
    assert_equal 200, last_response.status
    assert_equal @town_id, last_response_json.dig('data', 'town_id')
  end

  def test_anonymous_filter_reads_hide_inactive_records
    admin = admin_token

    patch '/api/v1/categories/desactive', { category_id: @category_id }.to_json, json_headers(admin)
    get '/api/v1/categories/show_all'
    ids = last_response_json['data'].map { |category| category['category_id'] }
    refute_includes ids, @category_id
    get '/api/v1/categories', { category_id: @category_id }
    assert_equal 404, last_response.status
    get '/api/v1/categories/sub', { category_id: @category_id }
    assert_equal 404, last_response.status

    patch '/api/v1/towns/desactive', { town_id: @town_id }.to_json, json_headers(admin)
    get '/api/v1/towns/town', { town_id: @town_id }
    assert_equal 404, last_response.status
    get '/api/v1/towns/state', { state_id: @state_id }
    town_ids = last_response_json['data'].map { |town| town['town_id'] }
    refute_includes town_ids, @town_id

    patch '/api/v1/states/desactive', { state_id: @state_id }.to_json, json_headers(admin)
    get '/api/v1/states'
    state_ids = last_response_json['data'].map { |state| state['state_id'] || state['id'] }
    refute_includes state_ids, @state_id
    get '/api/v1/states/id', { state_id: @state_id }
    assert_equal 404, last_response.status
    get '/api/v1/towns/state', { state_id: @state_id }
    assert_equal 404, last_response.status
    get '/api/v1/towns/town', { town_id: @town_id }
    assert_equal 404, last_response.status
  end

  def test_anonymous_filter_writes_are_rejected
    post '/api/v1/categories', { name: 'anon', parent_id: 0 }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/categories/desactive', { category_id: @category_id }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/categories/active', { category_id: @category_id }.to_json, json_headers
    assert_equal 401, last_response.status

    delete '/api/v1/categories', { category_id: @category_id }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/states/desactive', { state_id: @state_id }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/states/active', { state_id: @state_id }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/towns/desactive', { town_id: @town_id }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/towns/active', { town_id: @town_id }.to_json, json_headers
    assert_equal 401, last_response.status

    get '/api/v1/categories', { category_id: @category_id }
    assert_equal 200, last_response.status
  end

  def test_anonymous_writes_are_rejected
    ad_id = create_owner_ad

    post '/api/v1/ads', ad_payload(name: 'anon create').to_json, json_headers
    assert_equal 401, last_response.status

    patch "/api/v1/ads/#{ad_id}", ad_payload(name: 'anon edit').to_json, json_headers
    assert_equal 401, last_response.status

    delete "/api/v1/ads/#{ad_id}", {}, json_headers
    assert_equal 401, last_response.status

    post '/api/v1/pictures', { base64: TEST_PNG_BASE64, ad_id: ad_id }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/users', { name: 'Anon', phone: '555123456' }.to_json, json_headers
    assert_equal 401, last_response.status

    post '/api/v1/categories', { name: 'anon', parent_id: 0 }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/states/desactive', { state_id: @state_id }.to_json, json_headers
    assert_equal 401, last_response.status

    patch '/api/v1/towns/desactive', { town_id: @town_id }.to_json, json_headers
    assert_equal 401, last_response.status

    get "/api/v1/ads/#{ad_id}"
    assert_equal 200, last_response.status
    assert_equal 'laptop usada', last_response_json.dig('data', 'name')
  end

  def test_inactive_catalog_records_are_hidden
    ad_id = create_owner_ad(name: 'oculto catalogo')
    admin = admin_token

    patch '/api/v1/categories/desactive', { category_id: @category_id }.to_json, json_headers(admin)
    assert_equal 200, last_response.status
    assert_hidden(ad_id)

    patch '/api/v1/categories/active', { category_id: @category_id }.to_json, json_headers(admin)
    patch '/api/v1/towns/desactive', { town_id: @town_id }.to_json, json_headers(admin)
    assert_equal 200, last_response.status
    assert_hidden(ad_id)

    patch '/api/v1/towns/active', { town_id: @town_id }.to_json, json_headers(admin)
    patch '/api/v1/states/desactive', { state_id: @state_id }.to_json, json_headers(admin)
    assert_equal 200, last_response.status
    assert_hidden(ad_id)

    patch '/api/v1/states/active', { state_id: @state_id }.to_json, json_headers(admin)
    patch '/api/v1/users/deactivate', { user_id: @owner_id }.to_json, json_headers(admin)
    assert_equal 200, last_response.status
    assert_hidden(ad_id)

    get "/api/v1/ads/#{ad_id}", {}, json_headers(admin)
    assert_equal 200, last_response.status
  end

  private

  def assert_hidden(ad_id)
    get '/api/v1/ads'
    ids = last_response_json['data'].map { |ad| ad['id'] }
    refute_includes ids, ad_id

    get "/api/v1/ads/#{ad_id}"
    assert_equal 404, last_response.status

    get '/api/v1/pictures', { ad_id: ad_id }
    assert_equal 404, last_response.status
  end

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

  def create_owner_ad(overrides = {})
    post '/api/v1/ads', ad_payload(overrides).to_json, json_headers(@owner_token)
    last_response_json.dig('data', 'ad_id')
  end
end
