# frozen_string_literal: true

require_relative 'endpoints/categories'
require_relative 'endpoints/ads'
require_relative 'endpoints/users'
require_relative 'endpoints/states'
require_relative 'endpoints/towns'
require_relative 'endpoints/pictures'
require_relative '../rescues'
require_relative '../../utils/auth_middleware'
require 'grape-swagger'

module Routes
  module V1
    # Entry point class for routes
    class API < Grape::API
      include Rescues
      include Utils::AuthMiddleware
      version 'v1'
      format :json

      get :health do
        Services[:database].test_connection
        { status: 'ok' }
      rescue StandardError
        error!({ status: 'fail', message: 'Base de datos no disponible', code: 'UNAVAILABLE' }, 503)
      end

      mount Endpoints::Categories
      mount Endpoints::Ads
      mount Endpoints::Users
      mount Endpoints::States
      mount Endpoints::Towns
      mount Endpoints::Pictures

      add_swagger_documentation(
        api_version: 'v1',
        hide_documentation_path: false,
        mount_path: '/swagger_doc',
        info: {
          title: 'La Rikera API',
          description: 'API de anuncios. El catalogo y el resto de rutas, salvo health, registro y login, requieren JWT.'
        }
      )
    end
  end
end
