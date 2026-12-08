# frozen_string_literal: true

require './api/utils/jwt_auth'
require './api/business/users'

module Utils
  # Grape authentication middleware
  module AuthMiddleware
    def self.included(base)
      base.class_eval do
        # Before filter for authenticated routes
        before do
          # Skip auth for health check and login/register
          next if request.path.end_with?('/health') ||
                  request.path.end_with?('/users/login') ||
                  (request.path.end_with?('/users') && request.request_method == 'POST')

          token = Utils::JwtAuth.extract_token(request.headers['Authorization'])
          raise Utils::Error::MissingToken, 'Authorization header required' unless token

          payload = Utils::JwtAuth.decode(token)
          @current_user = Business::Users.new.find_by_id(payload['user_id'])
          raise Utils::Error::InvalidToken, 'User not found' unless @current_user

          # Check if user is active - a deactivated user should not have access
          unless @current_user.active
            raise Utils::Error::InvalidToken, 'Cuenta desactivada'
          end
        end

        # Helper to access current user
        helpers do
          def current_user
            @current_user
          end

          def current_user_id
            @current_user&.user_id
          end

          def current_user_roll
            @current_user&.roll
          end

          def admin?
            current_user_roll == 'admin'
          end
        end
      end
    end
  end
end