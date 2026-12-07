# frozen_string_literal: true

require './api/utils/jwt_auth'

module Rescues
  def self.included(base)
    base.class_eval do
      # JWT Authentication errors
      rescue_from Utils::Error::MissingToken do |e|
        error!({ status: 'fail', message: e.message, code: 'UNAUTHORIZED' }, 401)
      end

      rescue_from Utils::Error::InvalidToken do |e|
        error!({ status: 'fail', message: e.message, code: 'UNAUTHORIZED' }, 401)
      end

      rescue_from Utils::Error::TokenExpired do |e|
        error!({ status: 'fail', message: e.message, code: 'TOKEN_EXPIRED' }, 401)
      end

      # Validation errors
      rescue_from Utils::Validators::ValidationError do |e|
        error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
      end

      # Business logic errors
      rescue_from Business::Users::ValidationError do |e|
        error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
      end

      rescue_from Business::Users::AuthenticationError do |e|
        error!({ status: 'fail', message: e.message, code: 'UNAUTHORIZED' }, 401)
      end

      rescue_from Business::Users::NotFoundError do |e|
        error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
      end

      rescue_from Business::Ads::NotFoundError do |e|
        error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
      end

      # Database errors
      rescue_from Sequel::DatabaseError do |e|
        # Log the full error for debugging
        logger&.error("Database error: #{e.message}\n#{e.backtrace.join("\n")}")
        error!({ status: 'fail', message: 'Error de base de datos', code: 'DATABASE_ERROR' }, 500)
      end

      rescue_from Sequel::UniqueConstraintViolation do |e|
        error!({ status: 'fail', message: 'Registro duplicado', code: 'DUPLICATE_ENTRY' }, 409)
      end

      # Generic runtime errors
      rescue_from RuntimeError do |e|
        logger&.error("Runtime error: #{e.message}\n#{e.backtrace.join("\n")}")
        error!({ status: 'fail', message: 'Error interno del servidor', code: 'INTERNAL_ERROR' }, 500)
      end

      # Catch-all for any other StandardError
      rescue_from StandardError do |e|
        logger&.error("Unhandled error: #{e.class} - #{e.message}\n#{e.backtrace.join("\n")}")
        error!({ status: 'fail', message: 'Error interno del servidor', code: 'INTERNAL_ERROR' }, 500)
      end
    end
  end
end