# frozen_string_literal: true

require 'sequel'
require 'bcrypt'
require './api/tasks/services'

module Models
  class User < Sequel::Model(Services[:database][:users])
    unrestrict_primary_key
    plugin :timestamps, update_on_create: true, create: :created_at, update: :updated_at
    one_to_many :ads, key: :user_id

    # Virtual attribute for password (not stored in DB)
    attr_accessor :password

    def before_create
      super
      hash_password if password
    end

    def before_update
      super
      hash_password if password
    end

    def password=(new_password)
      @password = new_password
    end

    def verify_password(candidate_password)
      return false unless password_hash
      BCrypt::Password.new(password_hash) == candidate_password
    end

    def to_hash
      {
        user_id: user_id,
        name: name,
        phone: phone,
        email: email,
        roll: roll,
        active: active,
        created_at: created_at,
        updated_at: updated_at
      }
    end

    private

    def hash_password
      self.password_hash = BCrypt::Password.create(@password, cost: 12)
    end
  end
end