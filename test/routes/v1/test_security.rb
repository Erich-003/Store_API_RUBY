# frozen_string_literal: true

require './test/test_helper'

class TestSecurity < TestRoute
  def setup
    @owner = register_user
    @owner_token = @owner.dig('data', 'token')
    @owner_id = @owner.dig('data', 'user_id')
    @other = register_user(phone: '555888777', email: 'othersec@gmail.com')
    @other_token = @other.dig('data', 'token')
    @category_id = database[:categories].first[:category_id]
    @town_id = database[:towns].first[:town_id]
  end

  def test_raw_token_without_bearer_is_rejected
    get '/api/v1/states', {}, 'HTTP_AUTHORIZATION' => @owner_token
    assert_equal 401, last_response.status
    refute_includes last_response.body, @owner_token
  end

  def test_invalid_token_is_not_echoed
    bad = 'not-a-real-token-value'
    get '/api/v1/states', {}, 'HTTP_AUTHORIZATION' => "Bearer #{bad}"
    assert_equal 401, last_response.status
    refute_includes last_response.body, bad
    refute_includes last_response.body, 'backtrace'
  end

  def test_deactivated_user_token_is_rejected
    patch '/api/v1/users/deactivate', { user_id: @owner_id }.to_json, json_headers(admin_token)
    assert_equal 200, last_response.status

    get '/api/v1/states', {}, json_headers(@owner_token)
    assert_equal 401, last_response.status
  end

  def test_profile_update_rejects_role_and_user_id
    patch '/api/v1/users', {
      name: 'John Smith',
      phone: '555123456',
      roll: 'admin',
      user_id: @other.dig('data', 'user_id')
    }.to_json, json_headers(@owner_token)
    assert_equal 400, last_response.status

    owner = database[:users].where(user_id: @owner_id).first
    other = database[:users].where(user_id: @other.dig('data', 'user_id')).first
    assert_equal 'user', owner[:roll]
    assert_equal 'John Smith', other[:name]
  end

  def test_password_update_cannot_escalate_role
    patch '/api/v1/users', {
      name: 'John Smith',
      phone: '555123456',
      password: 'secret2'
    }.to_json, json_headers(@owner_token)
    assert_equal 200, last_response.status
    assert_equal 'user', last_response_json.dig('data', 'roll')
    assert_equal 'user', database[:users].where(user_id: @owner_id).first[:roll]
    refute last_response.body.include?('secret2')
    refute last_response.body.include?('password_hash')
  end

  def test_user_can_read_another_users_ad_and_public_contact
    ad_id = create_owner_ad
    get "/api/v1/ads/#{ad_id}", {}, json_headers(@other_token)
    assert_equal 200, last_response.status
    assert_equal ad_id, last_response_json.dig('data', 'id')
    assert_equal 'johnsmith@gmail.com', last_response_json.dig('data', 'contact', 'email')
    refute_includes last_response.body, 'password_hash'
    refute_includes last_response.body, @owner_token
  end

  def test_user_can_find_another_users_ad_by_search
    create_owner_ad(name: 'secreto unico')
    get '/api/v1/ads/search', { name: 'secreto' }, json_headers(@other_token)
    assert_equal 200, last_response.status
    names = last_response_json['data'].map { |ad| ad['name'] }
    assert_includes names, 'secreto unico'
  end

  def test_admin_can_read_another_users_ad
    ad_id = create_owner_ad
    get "/api/v1/ads/#{ad_id}", {}, json_headers(admin_token)
    assert_equal 200, last_response.status
    assert_equal ad_id, last_response_json.dig('data', 'id')
  end

  def test_ad_create_rejects_user_id_override
    post '/api/v1/ads', ad_payload.merge(user_id: @other.dig('data', 'user_id')).to_json, json_headers(@owner_token)
    assert_equal 400, last_response.status
    assert_equal 0, database[:ads].where(name: 'laptop usada').count
  end

  def test_other_user_can_read_but_cannot_update_picture
    ad_id = create_owner_ad
    post '/api/v1/pictures', { base64: TEST_PNG_BASE64, ad_id: ad_id }.to_json, json_headers(@owner_token)
    picture_id = last_response_json['data']

    get '/api/v1/pictures', { picture_id: picture_id }, json_headers(@other_token)
    assert_equal 200, last_response.status

    get '/api/v1/pictures', { ad_id: ad_id }, json_headers(@other_token)
    assert_equal 200, last_response.status

    patch '/api/v1/pictures', { picture_id: picture_id, base64: TEST_PNG_BASE64 }.to_json, json_headers(@other_token)
    assert_equal 403, last_response.status
  end

  def test_picture_update_rejects_ad_id_change
    ad_id = create_owner_ad
    post '/api/v1/pictures', { base64: TEST_PNG_BASE64, ad_id: ad_id }.to_json, json_headers(@owner_token)
    picture_id = last_response_json['data']

    patch '/api/v1/pictures', {
      picture_id: picture_id,
      base64: TEST_PNG_BASE64,
      ad_id: ad_id
    }.to_json, json_headers(@owner_token)
    assert_equal 400, last_response.status
  end

  def test_non_admin_cannot_mutate_catalog
    token = @owner_token
    post '/api/v1/categories', { name: 'hack', parent_id: 0 }.to_json, json_headers(token)
    assert_equal 403, last_response.status

    patch '/api/v1/categories/desactive', { category_id: @category_id }.to_json, json_headers(token)
    assert_equal 403, last_response.status

    delete '/api/v1/categories', { category_id: @category_id }.to_json, json_headers(token)
    assert_equal 403, last_response.status

    patch '/api/v1/states/active', { state_id: 1 }.to_json, json_headers(token)
    assert_equal 403, last_response.status

    patch '/api/v1/towns/active', { town_id: 1 }.to_json, json_headers(token)
    assert_equal 403, last_response.status

    patch '/api/v1/users/activate', { user_id: @other.dig('data', 'user_id') }.to_json, json_headers(token)
    assert_equal 403, last_response.status
  end

  def test_rejects_non_positive_ids_and_oversized_page
    get '/api/v1/states/id', { state_id: 0 }, json_headers(@owner_token)
    assert_equal 400, last_response.status

    get '/api/v1/towns/town', { town_id: -3 }, json_headers(@owner_token)
    assert_equal 400, last_response.status

    get '/api/v1/ads', { page: 1, per_page: 101 }, json_headers(@owner_token)
    assert_equal 400, last_response.status
  end

  def test_rejects_price_above_column_limit
    post '/api/v1/ads', ad_payload(price: 100_000_000).to_json, json_headers(@owner_token)
    assert_equal 400, last_response.status
  end

  def test_rejects_unsupported_image_type
    post '/api/v1/ads', ad_payload(images: [Base64.strict_encode64('not-an-image-bytes!!!!')]).to_json,
         json_headers(@owner_token)
    assert_equal 400, last_response.status
  end

  def test_error_response_hides_internal_details
    get '/api/v1/ads/999999', {}, json_headers(@owner_token)
    assert_equal 404, last_response.status
    refute_match(/SELECT|PG::|password_hash|JWT_SECRET|stack|backtrace/i, last_response.body)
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

  def create_owner_ad(overrides = {})
    post '/api/v1/ads', ad_payload(overrides).to_json, json_headers(@owner_token)
    last_response_json.dig('data', 'ad_id')
  end
end
