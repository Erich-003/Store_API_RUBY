# frozen_string_literal: true

require_relative 'endpoints/categories'
require_relative 'endpoints/ads'
require_relative 'endpoints/users'
require_relative 'endpoints/states'
require_relative 'endpoints/towns'
require_relative 'endpoints/pictures'
require_relative '../rescues'
require_relative '../../utils/auth_middleware'

module Routes
  module V1
    # Entry point class for routes
    class API < Grape::API
      include Rescues
      include Utils::AuthMiddleware
      version 'v1'
      format :json

      get :health do
        { status: 'ok' }
      end

      mount Endpoints::Categories
      mount Endpoints::Ads
      mount Endpoints::Users
      mount Endpoints::States
      mount Endpoints::Towns
      mount Endpoints::Pictures
    end
  end
end