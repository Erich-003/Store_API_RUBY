# frozen_string_literal: true

require './api/models/user'

module DAO
  # DAO Class to manage tracks
  class UserDAO
    include Singleton

    def add(name, phone, email, code, roll)
      
      model.insert(
        name: name,
        phone: phone,
        email: email,
        code: code,
        roll: roll
      )
    end

    def search(user_id)
      model.find(user_id: user_id, active: true)
    end

    def search_by_phone(phone)
      model.find(phone: phone)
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

    def update(user_id, name, phone, code)
      model.where(user_id: user_id).update(name: name, phone: phone, code: code)
    end

    def delete(user_id)
      model.where(user_id: user_id).delete
    end

    private

    def model
      Models::User
    end
  end
end
