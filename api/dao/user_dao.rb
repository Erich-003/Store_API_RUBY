# frozen_string_literal: true

require './api/models/user'

module DAO
  # DAO Class to manage users
  class UserDAO
    def add(name, phone, email, password, _roll = 'user')
      model.insert(
        name: name,
        phone: phone,
        email: email,
        password_hash: BCrypt::Password.create(password, cost: 12),
        roll: 'user'
      )
    end

    def search(user_id)
      model.find(user_id: user_id, active: true)
    end

    def search_by_phone(phone)
      model.find(phone: phone, active: true)
    end

    def search_admin(user_id)
      model.find(user_id: user_id)
    end

    def inactive(user_id)
      model.where(user_id: user_id, active: true).update(active: false)
    end

    def active(user_id)
      model.where(user_id: user_id, active: false).update(active: true)
    end

    def update(user_id, name, phone, password = nil)
      updates = { name: name, phone: phone }
      updates[:password_hash] = BCrypt::Password.create(password, cost: 12) if password
      model.where(user_id: user_id).update(updates)
    end

    def delete(user_id)
      model.where(user_id: user_id).delete
    end

    def db
      model.db
    end

    private

    def model
      Models::User
    end
  end
end
