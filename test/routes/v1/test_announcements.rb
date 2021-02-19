# frozen_string_literal: true

require './test/test_helper'

class TestAnnouncements < TestRoute
  def setup
    @configuration = ServiceConfig[:configuration]
  end

  def test_add_announcement
    user_id = add_user_for_testing()
    category_data = {
      name: 'moviles',
      parent_id: 0
    }
    post 'api/v1/categories', category_data
    category_id = last_response_json['data']

    announcement_data = {
      name: 'laptop ',
      price: '1111',
      description: 'asd',
      state: 'asd',
      user_id: user_id,
      category_id: category_id,
      town_id: 1
    }
    post 'api/v1/announcements', announcement_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_show_all_announcements
    user_id = add_user_for_testing
    add_announcement_for_testing(user_id)

    get 'api/v1/announcements'

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_announcement
    user_id = add_user_for_testing
    announcement_id = add_announcement_for_testing(user_id)

    search_announcement_data = {
      announcement_id: announcement_id
    }
    get 'api/v1/announcements/id',search_announcement_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_announcement_by_category
    user_id = add_user_for_testing
    announcement_id = add_announcement_for_testing(user_id)

    search_announcement_data = {
      category_id: category_id
    }
    get 'api/v1/announcements/category',search_announcement_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_update_announcement
    
    user_id = add_user_for_testing
    announcement_id = add_announcement_for_testing(user_id)

    update_announcement_data = {
      announcement_id: announcement_id,
      name: 'telefono',
      price: '1234',
      description: 'dsa',
      state: 'Se compra',
      category_id: category_id,
      town_id: 1
    }
    patch 'api/v1/announcements',update_announcement_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_delete_announcement
    user_id = add_user_for_testing
    announcement_id = add_announcement_for_testing(user_id)

    delete_announcement_data = {
      announcement_id: announcement_id
    }
    delete 'api/v1/announcements',delete_announcement_data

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

  def add_announcement_for_testing(user_id)
    
    category_data = {
      name: 'moviles',
      parent_id: 0
    }
    post 'api/v1/categories', category_data
    category_id = last_response_json['data']

    announcement_data = {
      name: 'laptop ',
      price: '1111',
      description: 'asd',
      state: 'asd',
      user_id: user_id,
      category_id: category_id,
      town_id: 1
    }
    post 'api/v1/announcements', announcement_data
    last_response_json['data']
  end
end
