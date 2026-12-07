# frozen_string_literal: true

require 'dry-validation'
require 'dry-schema'

module Utils
  # Validation schemas for API inputs
  module Validators
    # Price validator: max 2 decimal places, positive
    PriceType = Types::Params::Decimal.constrained(gteq: 0, format: /\A\d+(\.\d{1,2})?\z/)

    # User registration schema
    UserRegistration = Dry::Schema.Params do
      required(:name).filled(:string, min_size?: 2, max_size?: 100)
      required(:phone).filled(:string, format?: /\A[\d\s\-\+\(\)]{8,20}\z/)
      required(:email).filled(:string, format?: /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i)
      required(:password).filled(:string, min_size?: 4, max_size?: 72)  # bcrypt max 72 chars
      optional(:roll).maybe(:string, included_in?: %w[user admin])
    end

    # User login schema
    UserLogin = Dry::Schema.Params do
      required(:phone).filled(:string, format?: /\A[\d\s\-\+\(\)]{8,20}\z/)
      required(:password).filled(:string, min_size?: 4, max_size?: 72)
    end

    # User update schema
    UserUpdate = Dry::Schema.Params do
      required(:user_id).filled(:integer, gt?: 0)
      required(:name).filled(:string, min_size?: 2, max_size?: 100)
      required(:phone).filled(:string, format?: /\A[\d\s\-\+\(\)]{8,20}\z/)
      optional(:password).maybe(:string, min_size?: 4, max_size?: 72)
    end

    # Ad creation schema
    AdCreate = Dry::Schema.Params do
      required(:name).filled(:string, min_size?: 3, max_size?: 100)
      required(:price).filled(:decimal, gt?: 0, format?: /\A\d+(\.\d{1,2})?\z/)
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
      optional(:min_price).maybe(:decimal, gteq?: 0, format?: /\A\d+(\.\d{1,2})?\z/)
      optional(:max_price).maybe(:decimal, gteq?: 0, format?: /\A\d+(\.\d{1,2})?\z/)
      optional(:category_id).maybe(:integer, gt?: 0)
      optional(:town_id).maybe(:integer, gt?: 0)
      optional(:user_id).maybe(:integer, gt?: 0)
    end

    # Ad update schema
    AdUpdate = Dry::Schema.Params do
      required(:ad_id).filled(:integer, gt?: 0)
      optional(:images).maybe(:array).each(:string)
      required(:name).filled(:string, min_size?: 3, max_size?: 100)
      required(:price).filled(:decimal, gt?: 0, format?: /\A\d+(\.\d{1,2})?\z/)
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
      required(:base64).filled(:string, min_size?: 100)
      required(:ad_id).filled(:integer, gt?: 0)
    end

    # Picture update schema
    PictureUpdate = Dry::Schema.Params do
      required(:picture_id).filled(:integer, gt?: 0)
      required(:base64).filled(:string, min_size?: 100)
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
        result.to_h
      end

      def validate!(schema, params)
        validate(schema, params)
      end
    end

    class ValidationError < StandardError; end
  end
end