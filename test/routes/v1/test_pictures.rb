# frozen_string_literal: true

require './test/test_helper'

class TestPictures < TestRoute
  def setup
    user = register_user
    @token = user.dig('data', 'token')
    @category_id = database[:categories].first[:category_id]
    @town_id = database[:towns].first[:town_id]
    post '/api/v1/ads', {
      name: 'laptop usada',
      price: 25,
      description: 'Laptop en buen estado para trabajar',
      status: 'Se vende',
      category_id: @category_id,
      town_id: @town_id
    }.to_json, json_headers(@token)
    @ad_id = last_response_json.dig('data', 'ad_id')
  end

  def test_add_and_search_picture
    post '/api/v1/pictures', { base64: TEST_PNG_BASE64, ad_id: @ad_id }.to_json, json_headers(@token)
    assert_equal 201, last_response.status
    picture_id = last_response_json['data']

    get '/api/v1/pictures', { picture_id: picture_id }, json_headers(@token)
    assert_equal 200, last_response.status
    assert_equal picture_id, last_response_json.dig('data', 'picture_id')
  end

  def test_list_pictures_by_ad
    post '/api/v1/pictures', { base64: TEST_PNG_BASE64, ad_id: @ad_id }.to_json, json_headers(@token)
    get '/api/v1/pictures', { ad_id: @ad_id }, json_headers(@token)
    assert_equal 200, last_response.status
    refute_empty last_response_json['data']
  end

  def test_other_user_cannot_add_picture
    other = register_user(phone: '555000222', email: 'picother@gmail.com')
    post '/api/v1/pictures', { base64: TEST_PNG_BASE64, ad_id: @ad_id }.to_json, json_headers(other.dig('data', 'token'))
    assert_equal 403, last_response.status
  end
end
