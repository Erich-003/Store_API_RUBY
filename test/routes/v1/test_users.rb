# frozen_string_literal: true

require './test/test_helper'

class TestUsers < TestRoute
  def setup
    @configuration = ServiceConfig[:configuration]
  end

  def test_add_new_user
    user_data = {
      name: 'John Smith',
      phone: '1111',
      email: 'johnsmith@gmail.com',
      code: '1234'
    }
    post 'api/v1/users', user_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_login_user
    user_data = {
      name: 'John Smith',
      phone: '1111',
      email: 'johnsmith@gmail.com',
      code: '1234'
    }
    post 'api/v1/users', user_data

    login_data = {
      phone: '1111',
      code: '1234'
    }
    post 'api/v1/users/login',login_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_update_user
    user_data = {
      name: 'John Smith',
      phone: '1111',
      email: 'johnsmith@gmail.com',
      code: '1234'
    }
    post 'api/v1/users', user_data
    user_id = last_response_json['data']['user_id']

    update_user_data = {
      user_id: user_id,
      name: 'John weith',
      phone: '1234',
      email: 'johnsmith@gmail.com',
      code: '1111'
    }

    patch 'api/v1/users',update_user_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_delete_user
    user_data = {
      name: 'John Smith',
      phone: '1111',
      email: 'johnsmith@gmail.com',
      code: '1234'
    }
    post 'api/v1/users', user_data
    user_id = last_response_json['data']['user_id']

    category_data = {
      name: 'moviles',
      parent_id: 0
    }
    post 'api/v1/categories', category_data
    category_id = last_response_json['data']

    announcement_data = {
      name: 'laptop ',
      price: '1111',
      description: 'asdf',
      state: 'asdf',
      user_id: user_id,
      category_id: category_id,
      town_id: 1
    }
    post 'api/v1/announcements', announcement_data

    delete_user_data = {
      user_id: user_id
    }

    delete 'api/v1/users',delete_user_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_desactive_user
    user_data = {
      name: 'John Smith',
      phone: '1111',
      email: 'johnsmith@gmail.com',
      code: '1234'
    }
    post 'api/v1/users', user_data
    user_id = last_response_json['data']['user_id']

    data = {
      user_id: user_id
    }
    patch 'api/v1/users/desactive', data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_active_user
    user_data = {
      name: 'John Smith',
      phone: '1111',
      email: 'johnsmith@gmail.com',
      code: '1234'
    }
    post 'api/v1/users', user_data
    user_id = last_response_json['data']['user_id']

    data = {
      user_id: user_id
    }
    patch 'api/v1/users/desactive', data

    patch 'api/v1/users/active', data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end
end