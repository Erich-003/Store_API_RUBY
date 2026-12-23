# frozen_string_literal: true

require './test/test_helper'

class TestHealth < TestRoute
  def test_health_is_public
    get '/api/v1/health'
    assert_equal 200, last_response.status
    assert_equal 'ok', last_response_json['status']
  end

  def test_protected_route_requires_token
    get '/api/v1/states'
    assert_equal 401, last_response.status
  end
end
