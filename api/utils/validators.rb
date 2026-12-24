# frozen_string_literal: true

require 'dry-validation'
require 'dry-schema'

module Utils
  # Validation schemas for API inputs
  module Validators
    PHONE_FORMAT = /\A[\d\s\-\+\(\)]{8,20}\z/
    EMAIL_FORMAT = /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i
    PASSWORD_FORMAT_MIN = 4
    PASSWORD_MAX_BYTES = 72
    MAX_PRICE = 99_999_999.99
    MAX_PER_PAGE = 100

    # User registration schema
    UserRegistration = Dry::Schema.Params do
      required(:name).filled(:string, min_size?: 2, max_size?: 100)
      required(:phone).filled(:string, format?: PHONE_FORMAT)
      required(:email).filled(:string, format?: EMAIL_FORMAT)
      required(:password).filled(:string, min_size?: PASSWORD_FORMAT_MIN, max_size?: PASSWORD_MAX_BYTES)
    end

    # User login schema
    UserLogin = Dry::Schema.Params do
      required(:phone).filled(:string, format?: PHONE_FORMAT)
      required(:password).filled(:string, min_size?: PASSWORD_FORMAT_MIN, max_size?: PASSWORD_MAX_BYTES)
    end

    # User update schema
    UserUpdate = Dry::Schema.Params do
      required(:user_id).filled(:integer, gt?: 0)
      required(:name).filled(:string, min_size?: 2, max_size?: 100)
      required(:phone).filled(:string, format?: PHONE_FORMAT)
      optional(:password).maybe(:string, min_size?: PASSWORD_FORMAT_MIN, max_size?: PASSWORD_MAX_BYTES)
    end

    # Ad creation schema
    AdCreate = Dry::Schema.Params do
      required(:name).filled(:string, min_size?: 3, max_size?: 100)
      required(:price).filled(:decimal, gt?: 0, lteq?: MAX_PRICE)
      required(:description).filled(:string, min_size?: 10, max_size?: 5000)
      required(:status).filled(:string, included_in?: %w[Se\ vende Se\ alquila Vendido Alquilado Reservado])
      required(:user_id).filled(:integer, gt?: 0)
      required(:category_id).filled(:integer, gt?: 0)
      required(:town_id).filled(:integer, gt?: 0)
      optional(:images).maybe(:array).each(:string)
    end

    # Ad list filters schema
    AdFilters = Dry::Schema.Params do
      optional(:text).maybe(:string, max_size?: 100)
      optional(:status).maybe(:string, included_in?: %w[Se\ vende Se\ alquila Vendido Alquilado Reservado])
      optional(:min_price).maybe(:decimal, gteq?: 0, lteq?: MAX_PRICE)
      optional(:max_price).maybe(:decimal, gteq?: 0, lteq?: MAX_PRICE)
      optional(:category_id).maybe(:integer, gt?: 0)
      optional(:town_id).maybe(:integer, gt?: 0)
      optional(:state_id).maybe(:integer, gt?: 0)
      optional(:user_id).maybe(:integer, gt?: 0)
      optional(:page).maybe(:integer, gt?: 0)
      optional(:per_page).maybe(:integer, gt?: 0, lteq?: MAX_PER_PAGE)
    end

    # Ad update schema
    AdUpdate = Dry::Schema.Params do
      required(:ad_id).filled(:integer, gt?: 0)
      optional(:images).maybe(:array).each(:string)
      required(:name).filled(:string, min_size?: 3, max_size?: 100)
      required(:price).filled(:decimal, gt?: 0, lteq?: MAX_PRICE)
      required(:description).filled(:string, min_size?: 10, max_size?: 5000)
      required(:status).filled(:string, included_in?: %w[Se\ vende Se\ alquila Vendido Alquilado Reservado])
      required(:category_id).filled(:integer, gt?: 0)
      required(:town_id).filled(:integer, gt?: 0)
    end

    # Category creation schema
    CategoryCreate = Dry::Schema.Params do
      required(:name).filled(:string, min_size?: 2, max_size?: 50)
      required(:parent_id).filled(:integer, gteq?: 0)
    end

    # Picture upload schema
    PictureCreate = Dry::Schema.Params do
      required(:base64).filled(:string, min_size?: 20)
      required(:ad_id).filled(:integer, gt?: 0)
    end

    # Picture update schema
    PictureUpdate = Dry::Schema.Params do
      required(:picture_id).filled(:integer, gt?: 0)
      required(:base64).filled(:string, min_size?: 20)
    end

    # ID parameter schema
    IdParam = Dry::Schema.Params do
      required(:id).filled(:integer, gt?: 0)
    end

    # User ID param for desactive/active
    UserAction = Dry::Schema.Params do
      required(:user_id).filled(:integer, gt?: 0)
    end

    class << self
      def validate(schema, params)
        result = schema.call(params)
        if result.failure?
          errors = result.errors.to_h.map { |k, v| "#{k}: #{v.join(', ')}" }.join('; ')
          raise ValidationError, errors
        end
        payload = result.to_h
        validate_password_bytes!(payload[:password]) if payload.key?(:password) && payload[:password]
        payload
      end

      def validate!(schema, params)
        validate(schema, params)
      end

      def validate_password_bytes!(password)
        return if password.nil?
        return if password.to_s.bytesize <= PASSWORD_MAX_BYTES

        raise ValidationError, "password: must be at most #{PASSWORD_MAX_BYTES} bytes"
      end

      def validate_id!(value)
        validate!(IdParam, { id: value })
        Integer(value)
      end
    end

    class ValidationError < StandardError; end
  end
end
