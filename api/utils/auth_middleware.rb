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

          if public_route?(method, path)
            authenticate_optional!
            next
          end

          authenticate_required!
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
            return true if method == 'GET' && catalog_read?(path)

            false
          end

          def catalog_read?(path)
            return true if path == '/api/v1/ads'
            return true if path == '/api/v1/ads/search'
            return true if path == '/api/v1/pictures'
            return true if path.match?(%r{\A/api/v1/ads/\d+\z})
            return true if path == '/api/v1/categories'
            return true if path == '/api/v1/categories/show_all'
            return true if path == '/api/v1/categories/sub'
            return true if path == '/api/v1/states'
            return true if path == '/api/v1/states/id'
            return true if path == '/api/v1/towns/state'
            return true if path == '/api/v1/towns/town'

            false
          end

          def authenticate_required!
            token = Utils::JwtAuth.extract_token(authorization_header)
            raise Utils::Error::MissingToken, 'Authorization header required' unless token

            @current_user = user_from_token!(token)
          end

          # Public catalog reads stay available without a token. A bad or inactive
          # token is ignored there so viewing does not require a login.
          def authenticate_optional!
            token = Utils::JwtAuth.extract_token(authorization_header)
            return unless token

            @current_user = user_from_token(token)
          end

          def user_from_token!(token)
            user = user_from_token(token)
            raise Utils::Error::InvalidToken, 'Invalid token' unless user

            user
          end

          def user_from_token(token)
            payload = Utils::JwtAuth.decode(token)
            user_id = payload['user_id']
            return nil unless user_id

            user = Business::Users.new.find_by_id(user_id)
            return nil unless user

            unless user.active
              raise Utils::Error::InvalidToken, 'Cuenta desactivada' unless public_catalog_request?

              return nil
            end

            user
          rescue Utils::Error::InvalidToken, Utils::Error::TokenExpired
            raise unless public_catalog_request?

            nil
          end

          def public_catalog_request?
            public_route?(request.request_method, request.path)
          end
        end
      end
    end
  end
end
