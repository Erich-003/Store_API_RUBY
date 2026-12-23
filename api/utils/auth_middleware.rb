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
          path = request.path
          method = request.request_method

          next if method == 'OPTIONS'
          next if path.end_with?('/health')
          next if path.include?('/swagger_doc')
          next if path.end_with?('/users/login')
          next if path.end_with?('/users') && method == 'POST'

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

          def require_admin!
            return if admin?

            error!({ status: 'fail', message: 'Solo administradores', code: 'FORBIDDEN' }, 403)
          end
        end
      end
    end
  end
end
