# frozen_string_literal: true

require './test/test_helper'

class TestTowns < TestRoute
  def setup
    @user = user_token_from_registration
    @admin = admin_token
  end

  def test_show_all_towns
    get '/api/v1/towns', {}, json_headers(@user)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
    refute_empty last_response_json['data']
  end

  def test_search_by_state
    get '/api/v1/towns/state', { state_id: 1 }, json_headers(@user)
    assert_equal 200, last_response.status
    refute_empty last_response_json['data']
  end

  def test_search_town
    get '/api/v1/towns/town', { town_id: 1 }, json_headers(@user)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
  end

  def test_desactive_and_active_town
    patch '/api/v1/towns/desactive', { town_id: 1 }.to_json, json_headers(@admin)
    assert_equal 200, last_response.status

    get '/api/v1/towns/state', { state_id: 1 }, json_headers(@user)
    ids = last_response_json['data'].map { |town| town['town_id'] }
    refute_includes ids, 1

    patch '/api/v1/towns/active', { town_id: 1 }.to_json, json_headers(@admin)
    assert_equal 200, last_response.status
  end

  def test_non_admin_cannot_deactivate_town
    patch '/api/v1/towns/desactive', { town_id: 1 }.to_json, json_headers(@user)
    assert_equal 403, last_response.status
  end

  def test_missing_town_returns_404
    get '/api/v1/towns/town', { town_id: 999_999 }, json_headers(@user)
    assert_equal 404, last_response.status
  end
end
