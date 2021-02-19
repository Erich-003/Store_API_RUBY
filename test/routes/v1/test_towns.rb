# frozen_string_literal: true

require './test/test_helper'

class TestTowns < TestRoute
  def setup
    @configuration = ServiceConfig[:configuration]
  end

  def test_show_all_towns
    get 'api/v1/towns'

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_by_state
      search_data = {
          state_id: 1
      }
      get 'api/v1/towns/state', search_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_town
      search_data = {
          town_id: 1
      }
      get 'api/v1/towns/town', search_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_desactive_town
    data = {
      town_id: 1
    }
    patch 'api/v1/towns/desactive', data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_active_town
    data = {
      town_id: 1
    }
    patch 'api/v1/towns/desactive', data

    patch 'api/v1/towns/active', data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end
end