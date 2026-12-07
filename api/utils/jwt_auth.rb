# frozen_string_literal: true

require 'jwt'
require_relative 'config'

module Utils
  # JWT Authentication utility
  class JwtAuth
    ALGORITHM = 'HS256'.freeze
    TOKEN_EXPIRY = 24 * 60 * 60 # 24 hours

    class << self
      def secret_key
        config = Config.load_config
        config['JWT_SECRET'] || raise('JWT_SECRET not configured')
      end

      def encode(payload)
        payload[:exp] = Time.now.to_i + TOKEN_EXPIRY
        payload[:iat] = Time.now.to_i
        JWT.encode(payload, secret_key, ALGORITHM)
      end

      def decode(token)
        decoded = JWT.decode(token, secret_key, true, { algorithm: ALGORITHM })
        decoded[0] # payload
      rescue JWT::ExpiredSignature
        raise Error::TokenExpired, 'Token has expired'
      rescue JWT::DecodeError => e
        raise Error::InvalidToken, "Invalid token: #{e.message}"
      end

      def auth_header(token)
        "Bearer #{token}"
      end

      def extract_token(auth_header)
        return nil unless auth_header
        auth_header.gsub('Bearer ', '')
      end
    end
  end

  module Error
    class TokenExpired < StandardError; end
    class InvalidToken < StandardError; end
    class MissingToken < StandardError; end
  end
end