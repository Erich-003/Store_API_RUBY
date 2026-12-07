# frozen_string_literal: true

require 'rack/cors'
require 'rack/attack'

# CORS Configuration - Restrict to specific origins
allowed_origins = ENV['CORS_ORIGINS']&.split(',') || ['http://localhost:3000', 'http://localhost:8080', 'http://127.0.0.1:3000']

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
Rack::Attack.cache.store = Rack::Attack::StoreProxy::MemoryStoreProxy.new if defined?(Rack::Attack::StoreProxy)

use Rack::Attack do
  # Throttle login attempts: 5 per minute per IP
  throttle('logins/ip', limit: 5, period: 60) do |req|
    req.ip if req.path == '/api/v1/users/login' && req.post?
  end

  # Throttle user registration: 3 per hour per IP
  throttle('registrations/ip', limit: 3, period: 3600) do |req|
    req.ip if req.path == '/api/v1/users' && req.post?
  end

  # Throttle ad creation: 10 per hour per authenticated user
  throttle('ads/user', limit: 10, period: 3600) do |req|
    if req.path == '/api/v1/ads' && req.post?
      auth_header = req.env['HTTP_AUTHORIZATION']
      auth_header&.gsub('Bearer ', '')
    end
  end

  # Throttle general API: 100 requests per minute per IP
  throttle('api/ip', limit: 100, period: 60) do |req|
    req.ip if req.path.start_with?('/api/')
  end

  # Blocklist (example - add malicious IPs here)
  blocklist('block bad ips') do |req|
    # ['192.168.1.100'].include?(req.ip)
    false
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