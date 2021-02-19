# frozen_string_literal: true

require './test/test_helper'

class TestCategories < TestRoute
  def setup
    @configuration = ServiceConfig[:configuration]
  end

  def test_add_category
    category_data = {
        name: 'moviles',
        parent_id: 0
      }
      post 'api/v1/categories', category_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_show_all_categories
    get 'api/v1/categories/show_all'

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_category
    category_data = {
        name: 'moviles',
        parent_id: 0
      }
      post 'api/v1/categories', category_data
      category_id = last_response_json['data']

      search_data = {
          category_id: category_id
      }
      get 'api/v1/categories', search_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_subcategories
    category_data = {
        name: 'moviles',
        parent_id: 0
      }
      post 'api/v1/categories', category_data
      category_id = last_response_json['data']

    subcategory_data = {
        name: 'moviles',
        parent_id: category_id
      }
      post 'api/v1/categories', subcategory_data

      search_data = {
          category_id: category_id
      }
      get 'api/v1/categories/sub', search_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_desactive_category
    category_data = {
      name: 'moviles',
      parent_id: 0
    }
    post 'api/v1/categories', category_data
    category_id = last_response_json['data']

    data = {
      category_id: category_id
    }
    patch 'api/v1/categories/desactive', data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_active_category
    category_data = {
      name: 'moviles',
      parent_id: 0
    }
    post 'api/v1/categories', category_data
    category_id = last_response_json['data']

    data = {
      category_id: category_id
    }
    patch 'api/v1/categories/desactive', data

    patch 'api/v1/categories/active', data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end
end