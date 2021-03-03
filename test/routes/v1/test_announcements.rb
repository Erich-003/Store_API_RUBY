# frozen_string_literal: true

require './test/test_helper'

class Testads < TestRoute
  def setup
    @configuration = ServiceConfig[:configuration]
  end

  def test_add_ad
    user_id = add_user_for_testing()
    category_data = {
      name: 'moviles',
      parent_id: 0
    }
    post 'api/v1/categories', category_data
    category_id = last_response_json['data']

    ad_data = {
      name: 'laptop ',
      price: '1111',
      description: 'asd',
      state: 'asd',
      user_id: user_id,
      category_id: category_id,
      town_id: 1
    }
    post 'api/v1/ads', ad_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_show_all_ads
    user_id = add_user_for_testing
    add_ad_for_testing(user_id)

    get 'api/v1/ads'

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_ad
    user_id = add_user_for_testing
    ad_id = add_ad_for_testing(user_id)

    search_ad_data = {
      ad_id: ad_id
    }
    get 'api/v1/ads/id',search_ad_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_ad_by_category
    user_id = add_user_for_testing
    ad_id = add_ad_for_testing(user_id)

    search_ad_data = {
      category_id: category_id
    }
    get 'api/v1/ads/category',search_ad_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_update_ad
    
    user_id = add_user_for_testing
    ad_id = add_ad_for_testing(user_id)

    update_ad_data = {
      ad_id: ad_id,
      name: 'telefono',
      price: '1234',
      description: 'dsa',
      state: 'Se compra',
      category_id: category_id,
      town_id: 1
    }
    patch 'api/v1/ads',update_ad_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_delete_ad
    user_id = add_user_for_testing
    ad_id = add_ad_for_testing(user_id)

    delete_ad_data = {
      ad_id: ad_id
    }
    delete 'api/v1/ads',delete_ad_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  private

  def add_user_for_testing
    user_data = {
      name: 'John Smith',
      phone: '1111',
      email: 'johnsmith@gmail.com',
      code: '1234'
    }
    post 'api/v1/users', user_data
    last_response_json['data']['user_id']
  end

  def add_ad_for_testing(user_id)
    
    category_data = {
      name: 'moviles',
      parent_id: 0
    }
    post 'api/v1/categories', category_data
    category_id = last_response_json['data']

    ad_data = {
      name: 'laptop ',
      price: '1111',
      description: 'asd',
      state: 'asd',
      user_id: user_id,
      category_id: category_id,
      town_id: 1
    }
    post 'api/v1/ads', ad_data
    last_response_json['data']
  end
end
