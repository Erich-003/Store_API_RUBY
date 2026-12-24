# frozen_string_literal: true

require './api/utils/jwt_auth'
require './api/business/users'
require './api/business/ads'
require './api/business/categories'
require './api/business/pictures'
require './api/business/states'
require './api/business/towns'

module Rescues
  def self.included(base)
    base.class_eval do
      rescue_from Sequel::DatabaseError do |e|
        API::Root.logger.error("Database error: #{Rescues.safe_log_message(e)}")
        error!({ status: 'fail', message: 'Error de base de datos', code: 'DATABASE_ERROR' }, 500)
      end

      rescue_from Sequel::ForeignKeyConstraintViolation do |e|
        API::Root.logger.error("Foreign key error: #{Rescues.safe_log_message(e)}")
        error!({ status: 'fail', message: 'El registro esta en uso o referencia datos inexistentes', code: 'CONFLICT' }, 409)
      end

      rescue_from Sequel::UniqueConstraintViolation do |_e|
        error!({ status: 'fail', message: 'Registro duplicado', code: 'DUPLICATE_ENTRY' }, 409)
      end

      rescue_from Utils::Validators::ValidationError do |e|
        error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
      end

      # Grape raises these for missing params and invalid JSON. The StandardError
      # handler below would otherwise turn them into HTTP 500.
      rescue_from Grape::Exceptions::ValidationErrors do |e|
        error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
      end

      rescue_from Grape::Exceptions::InvalidMessageBody do |e|
        error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
      end

      rescue_from Business::Users::ValidationError do |e|
        error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
      end

      rescue_from Business::Ads::ValidationError do |e|
        error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
      end

      rescue_from Business::Pictures::ValidationError do |e|
        error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
      end

      rescue_from Business::Users::AuthenticationError do |e|
        error!({ status: 'fail', message: e.message, code: 'UNAUTHORIZED' }, 401)
      end

      rescue_from Business::Users::ConflictError do |e|
        error!({ status: 'fail', message: e.message, code: 'DUPLICATE_ENTRY' }, 409)
      end

      rescue_from Business::Categories::ConflictError do |e|
        error!({ status: 'fail', message: e.message, code: 'CONFLICT' }, 409)
      end

      rescue_from Business::Users::NotFoundError do |e|
        error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
      end

      rescue_from Business::Ads::NotFoundError do |e|
        error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
      end

      rescue_from Business::Categories::NotFoundError do |e|
        error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
      end

      rescue_from Business::Pictures::NotFoundError do |e|
        error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
      end

      rescue_from Business::States::NotFoundError do |e|
        error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
      end

      rescue_from Business::Towns::NotFoundError do |e|
        error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
      end

      rescue_from Utils::Error::MissingToken do |e|
        error!({ status: 'fail', message: e.message, code: 'UNAUTHORIZED' }, 401)
      end

      rescue_from Utils::Error::InvalidToken do |e|
        error!({ status: 'fail', message: e.message, code: 'UNAUTHORIZED' }, 401)
      end

      rescue_from Utils::Error::TokenExpired do |e|
        error!({ status: 'fail', message: e.message, code: 'TOKEN_EXPIRED' }, 401)
      end

      rescue_from RuntimeError do |e|
        API::Root.logger.error("Runtime error: #{Rescues.safe_log_message(e)}")
        error!({ status: 'fail', message: 'Error interno del servidor', code: 'INTERNAL_ERROR' }, 500)
      end

      rescue_from StandardError do |e|
        API::Root.logger.error("Unhandled error: #{e.class} - #{Rescues.safe_log_message(e)}")
        error!({ status: 'fail', message: 'Error interno del servidor', code: 'INTERNAL_ERROR' }, 500)
      end
    end
  end

  def self.safe_log_message(error)
    message = error.message.to_s
    message = message.gsub(/Bearer\s+\S+/i, 'Bearer [FILTERED]')
    message = message.gsub(/(password|password_hash|token|jwt|secret|authorization)\S*/i, '[FILTERED]')
    message.gsub(/[A-Za-z0-9_\-]{20,}\.[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}/, '[FILTERED]')
  end
end
