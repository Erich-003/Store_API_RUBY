# frozen_string_literal: true

require './test/test_helper'

class TestCategories < TestRoute
  def setup
    @admin = admin_token
    @user = user_token_from_registration
  end

  def test_add_category
    post '/api/v1/categories', { name: 'moviles', parent_id: 0 }.to_json, json_headers(@admin)
    assert_equal 201, last_response.status
    assert_equal 'success', last_response_json['status']
  end

  def test_non_admin_cannot_add_category
    post '/api/v1/categories', { name: 'moviles', parent_id: 0 }.to_json, json_headers(@user)
    assert_equal 403, last_response.status
  end

  def test_show_all_categories
    get '/api/v1/categories/show_all', {}, json_headers(@user)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
    refute_empty last_response_json['data']
  end

  def test_search_category
    category_id = database[:categories].first[:category_id]
    get '/api/v1/categories', { category_id: category_id }, json_headers(@user)
    assert_equal 200, last_response.status
    assert_equal 0, last_response_json.dig('data', 'parent_id')
  end

  def test_search_subcategories
    post '/api/v1/categories', { name: 'moviles', parent_id: 0 }.to_json, json_headers(@admin)
    parent_id = last_response_json['data']
    post '/api/v1/categories', { name: 'android', parent_id: parent_id }.to_json, json_headers(@admin)

    get '/api/v1/categories/sub', { category_id: parent_id }, json_headers(@user)
    assert_equal 200, last_response.status
    assert_equal 'android', last_response_json['data'].first['name']
  end

  def test_search_nested_subcategory_by_id
    post '/api/v1/categories', { name: 'moviles', parent_id: 0 }.to_json, json_headers(@admin)
    parent_id = last_response_json['data']
    post '/api/v1/categories', { name: 'android', parent_id: parent_id }.to_json, json_headers(@admin)
    child_id = last_response_json['data']

    get '/api/v1/categories', { category_id: child_id }, json_headers(@user)
    assert_equal 200, last_response.status
    assert_equal child_id, last_response_json.dig('data', 'category_id')
  end

  def test_desactive_and_active_category
    post '/api/v1/categories', { name: 'temporal', parent_id: 0 }.to_json, json_headers(@admin)
    category_id = last_response_json['data']

    patch '/api/v1/categories/desactive', { category_id: category_id }.to_json, json_headers(@admin)
    assert_equal 200, last_response.status

    patch '/api/v1/categories/active', { category_id: category_id }.to_json, json_headers(@admin)
    assert_equal 200, last_response.status
  end

  def test_missing_category_returns_404
    get '/api/v1/categories', { category_id: 999_999 }, json_headers(@user)
    assert_equal 404, last_response.status
  end
end
