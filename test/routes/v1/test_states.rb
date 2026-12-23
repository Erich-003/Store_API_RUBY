# frozen_string_literal: true

require './test/test_helper'

class TestStates < TestRoute
  def setup
    @user = user_token_from_registration
    @admin = admin_token
  end

  def test_show_all_states
    get '/api/v1/states', {}, json_headers(@user)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
    refute_empty last_response_json['data']
  end

  def test_search_state
    get '/api/v1/states/id', { state_id: 1 }, json_headers(@user)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
  end

  def test_desactive_and_active_state
    patch '/api/v1/states/desactive', { state_id: 1 }.to_json, json_headers(@admin)
    assert_equal 200, last_response.status

    patch '/api/v1/states/active', { state_id: 1 }.to_json, json_headers(@admin)
    assert_equal 200, last_response.status
  end

  def test_non_admin_cannot_deactivate_state
    patch '/api/v1/states/desactive', { state_id: 1 }.to_json, json_headers(@user)
    assert_equal 403, last_response.status
  end

  def test_missing_state_returns_404
    get '/api/v1/states/id', { state_id: 999_999 }, json_headers(@user)
    assert_equal 404, last_response.status
  end
end
