# frozen_string_literal: true

require './test/test_helper'

class TestUsers < TestRoute
  def test_add_new_user
    body = register_user
    assert_equal 201, last_response.status
    assert_equal 'success', body['status']
    assert_equal 'user', body.dig('data', 'roll')
    refute_nil body.dig('data', 'token')
  end

  def test_empty_registration_returns_validation_error
    post '/api/v1/users', {}.to_json, json_headers
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
    refute_equal 'INTERNAL_ERROR', last_response_json['code']
    refute_includes last_response.body, 'Error interno del servidor'
  end

  def test_blank_registration_returns_validation_error
    post '/api/v1/users', { name: '', phone: '', email: '', password: '' }.to_json, json_headers
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
  end

  def test_invalid_registration_returns_validation_error
    register_user(name: 'A', phone: '1', email: 'bad', password: 'x')
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
  end

  def test_invalid_json_registration_returns_validation_error
    post '/api/v1/users', '{', json_headers
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
  end

  def test_empty_login_returns_validation_error
    post '/api/v1/users/login', {}.to_json, json_headers
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
  end

  def test_empty_profile_update_returns_validation_error
    token = user_token_from_registration
    patch '/api/v1/users', {}.to_json, json_headers(token)
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
  end

  def test_public_registration_rejects_admin_role
    register_user(roll: 'admin', phone: '555123457', email: 'role@gmail.com')
    assert_equal 400, last_response.status
    assert_equal 'VALIDATION_ERROR', last_response_json['code']
    assert_nil database[:users].where(phone: '555123457').first
  end

  def test_public_registration_forces_user_role
    body = register_user(phone: '555123459', email: 'plain@gmail.com')
    assert_equal 201, last_response.status
    assert_equal 'user', body.dig('data', 'roll')
  end

  def test_login_user
    register_user
    body = login_user('555123456', 'secret')
    assert_equal 'success', body['status']
    refute_nil body.dig('data', 'token')
  end

  def test_login_rejects_bad_password
    register_user
    login_user('555123456', 'wrong-password')
    assert_equal 401, last_response.status
  end

  def test_update_user
    token = user_token_from_registration
    patch '/api/v1/users', { name: 'John Smith', phone: '555123456' }.to_json, json_headers(token)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
  end

  def test_update_user_duplicate_phone
    register_user(phone: '555123458', email: 'other@gmail.com')
    token = user_token_from_registration
    patch '/api/v1/users', { name: 'John Smith', phone: '555123458' }.to_json, json_headers(token)
    assert_equal 409, last_response.status
  end

  def test_user_can_delete_own_account
    body = register_user
    token = body.dig('data', 'token')
    user_id = body.dig('data', 'user_id')
    delete '/api/v1/users', { user_id: user_id }.to_json, json_headers(token)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
    assert_nil database[:users].where(user_id: user_id).first
  end

  def test_non_admin_cannot_delete_another_user
    victim_id = register_user.dig('data', 'user_id')
    other = register_user(phone: '555123460', email: 'deleter@gmail.com')
    delete '/api/v1/users', { user_id: victim_id }.to_json, json_headers(other.dig('data', 'token'))
    assert_equal 403, last_response.status
    refute_nil database[:users].where(user_id: victim_id).first
  end

  def test_admin_can_delete_user
    user_id = register_user.dig('data', 'user_id')
    delete '/api/v1/users', { user_id: user_id }.to_json, json_headers(admin_token)
    assert_equal 200, last_response.status
    assert_equal 'success', last_response_json['status']
    assert_nil database[:users].where(user_id: user_id).first
  end

  def test_deactivate_and_activate_user
    user_id = register_user.dig('data', 'user_id')
    token = admin_token
    patch '/api/v1/users/deactivate', { user_id: user_id }.to_json, json_headers(token)
    assert_equal 200, last_response.status

    login_user('555123456', 'secret')
    assert_equal 401, last_response.status

    patch '/api/v1/users/activate', { user_id: user_id }.to_json, json_headers(token)
    assert_equal 200, last_response.status
  end

  def test_non_admin_cannot_deactivate_user
    user_id = register_user.dig('data', 'user_id')
    token = last_response_json.dig('data', 'token')
    patch '/api/v1/users/deactivate', { user_id: user_id }.to_json, json_headers(token)
    assert_equal 403, last_response.status
  end
end
