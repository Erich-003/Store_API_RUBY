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

          next if public_route?(method, path)

          token = Utils::JwtAuth.extract_token(authorization_header)
          raise Utils::Error::MissingToken, 'Authorization header required' unless token

          payload = Utils::JwtAuth.decode(token)
          user_id = payload['user_id']
          raise Utils::Error::InvalidToken, 'Invalid token' unless user_id

          @current_user = Business::Users.new.find_by_id(user_id)
          raise Utils::Error::InvalidToken, 'Invalid token' unless @current_user

          # A deactivated account must not keep using a token issued earlier.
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

          def require_owner_or_admin!(owner_id)
            return if admin? || owner_id.to_i == current_user_id.to_i

            error!({ status: 'fail', message: 'No autorizado', code: 'FORBIDDEN' }, 403)
          end

          # Grape drops undeclared keys from `params`, so privilege fields are
          # read from the raw request and rejected instead of ignored.
          def reject_privilege_fields!(*keys)
            raw = raw_request_params
            present = keys.map(&:to_s).select { |key| raw.key?(key) || raw.key?(key.to_sym) }
            return if present.empty?

            error!(
              { status: 'fail', message: "Campos no permitidos: #{present.join(', ')}", code: 'VALIDATION_ERROR' },
              400
            )
          end

          def raw_request_params
            query = request.GET rescue {}
            body = {}
            if request.media_type.to_s.include?('json')
              request.body.rewind if request.body.respond_to?(:rewind)
              raw_body = request.body.read.to_s
              request.body.rewind if request.body.respond_to?(:rewind)
              parsed = raw_body.strip.empty? ? {} : JSON.parse(raw_body)
              body = parsed if parsed.is_a?(Hash)
            else
              body = request.POST rescue {}
            end
            query.merge(body)
          rescue JSON::ParserError
            query
          end

          def authorization_header
            request.headers['Authorization'] || request.env['HTTP_AUTHORIZATION']
          end

          def public_route?(method, path)
            return true if method == 'OPTIONS'
            return true if method == 'GET' && path == '/api/v1/health'
            return true if method == 'GET' && path.start_with?('/api/v1/swagger_doc')
            return true if method == 'POST' && path == '/api/v1/users/login'
            return true if method == 'POST' && path == '/api/v1/users'

            false
          end
        end
      end
    end
  end
end
