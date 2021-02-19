# frozen_string_literal: true

require './test/test_helper'

class TestStates < TestRoute
  def setup
    @configuration = ServiceConfig[:configuration]
  end

  def test_show_all_states
    get 'api/v1/states'

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_search_state
      search_data = {
          state_id: 1
      }
      get 'api/v1/states/id', search_data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_desactive_state
    data = {
      state_id: 1
    }
    patch 'api/v1/states/desactive', data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end

  def test_active_state
    data = {
      state_id: 1
    }
    patch 'api/v1/states/desactive', data

    patch 'api/v1/states/active', data

    assert_equal 'success', last_response_json['status']
    assert_equal 'OK', last_response_json['message']
  end
end