# frozen_string_literal: true

require 'dotenv'
Dotenv.load

require 'active_support'
require 'active_support/cache'
require 'rack/cors'
require 'rack/attack'

# CORS Configuration - Restrict to specific origins
configured_origins = ENV['CORS_ORIGINS'].to_s.split(',').map(&:strip).reject(&:empty?)
allowed_origins = if ENV.key?('CORS_ORIGINS')
                    configured_origins
                  else
                    [
                      'http://localhost:3000',
                      'http://localhost:8080',
                      'http://localhost:5173',
                      'http://127.0.0.1:3000',
                      'http://127.0.0.1:5173'
                    ]
                  end
allowed_origins.reject! { |origin| origin == '*' }

use Rack::Cors do
  allow do
    origins(*allowed_origins)
    resource '*',
             headers: :any,
             methods: %i[get post options put patch delete],
             credentials: true,
             max_age: 86400
  end
end

# Rate Limiting with Rack::Attack
Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

use Rack::Attack do
  # Throttle login attempts: 5 per minute per IP
  throttle('logins/ip', limit: 5, period: 60) do |req|
    req.ip if req.path == '/api/v1/users/login' && req.post?
  end

  # Throttle user registration: 3 per hour per IP
  throttle('registrations/ip', limit: 3, period: 3600) do |req|
    req.ip if req.path == '/api/v1/users' && req.post?
  end

  # Throttle ad creation: 10 per hour per IP (token is not a stable user id)
  throttle('ads/ip', limit: 10, period: 3600) do |req|
    req.ip if req.path == '/api/v1/ads' && req.post?
  end

  # Throttle general API: 100 requests per minute per IP
  throttle('api/ip', limit: 100, period: 60) do |req|
    req.ip if req.path.start_with?('/api/')
  end

  # Custom response for throttled requests
  self.throttled_response = lambda do |_env|
    [
      429,
      { 'Content-Type' => 'application/json' },
      [{ status: 'fail', message: 'Demasiadas solicitudes. Intenta de nuevo más tarde.', code: 'RATE_LIMITED' }.to_json]
    ]
  end
end

# Load application (migrations/seeds should be run separately via rake tasks)
require File.expand_path('application', __dir__)
run API::Root
