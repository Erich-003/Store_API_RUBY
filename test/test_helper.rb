# frozen_string_literal: true

ENV['RACK_ENV'] = 'test'
ENV['RIDE_MANAGEMENT__DB_HOST'] ||= 'localhost'
ENV['RIDE_MANAGEMENT__DB_DATABASE'] = ENV.fetch('TEST_DB_DATABASE', 'larikera_api_test')
ENV['RIDE_MANAGEMENT__DB_USER'] ||= 'postgres'
ENV['RIDE_MANAGEMENT__DB_PASSWORD'] ||= 'postgres'
ENV['RIDE_MANAGEMENT__JWT_SECRET'] ||= 'test-jwt-secret-not-for-production-0123456789'

require 'simplecov'
SimpleCov.start { add_filter('/test/') }

require 'minitest/autorun'
require 'minitest/unit'
require 'mocha/minitest'
require 'webmock/minitest'
require 'time'
require 'colorize'
require 'minitest/reporters'
require 'rack/test'
require 'byebug'
require 'faker'
require 'base64'
require 'json'

require './application'
require './api/tasks/seeder'

Minitest::Reporters.use!(Minitest::Reporters::SpecReporter.new)

# Tiny valid 1x1 PNG.
TEST_PNG_BASE64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=='

class Test < Minitest::Test
  def run
    Sequel.transaction([database], rollback: :always) do
      Seeder.run_seeds!(:test)
      super
    end
  end

  protected

  def database
    @database ||= Services[:database]
  end
end

class TestRoute < Test
  include Rack::Test::Methods

  def app
    API::Root
  end

  def last_response_json
    JSON.parse(last_response.body)
  end

  def json_headers(token = nil)
    headers = { 'CONTENT_TYPE' => 'application/json' }
    headers['HTTP_AUTHORIZATION'] = "Bearer #{token}" if token
    headers
  end

  def register_user(overrides = {})
    payload = {
      name: 'John Smith',
      phone: '555123456',
      email: 'johnsmith@gmail.com',
      password: 'secret'
    }.merge(overrides)
    post '/api/v1/users', payload.to_json, json_headers
    last_response_json
  end

  def login_user(phone, password)
    post '/api/v1/users/login', { phone: phone, password: password }.to_json, json_headers
    last_response_json
  end

  def admin_token
    login_user('555000111', 'admin123').dig('data', 'token')
  end

  def user_token_from_registration(overrides = {})
    register_user(overrides).dig('data', 'token')
  end
end
