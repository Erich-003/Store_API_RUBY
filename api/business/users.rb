# frozen_string_literal: true

require './api/dao/user_dao'
require './api/models/ad'
require './api/utils/jwt_auth'
require './api/utils/validators'

module Business
  class Users
    def initialize(user_dao = DAO::UserDAO.new)
      @user_dao = user_dao
    end

    def add_user(name, phone, email, password, roll = 'user')
      # Force 'user' role for public registration; admin role creation is restricted
      actual_roll = 'user'

      # Validate input
      Utils::Validators.validate!(Utils::Validators::UserRegistration, {
        name: name,
        phone: phone,
        email: email,
        password: password,
        roll: actual_roll
      })

      user_id = @user_dao.add(name, phone, email, password, actual_roll)
      user = @user_dao.search(user_id)

      # Generate JWT token
      token = Utils::JwtAuth.encode(user_id: user.user_id, roll: user.roll)

      user.to_hash.merge(token: token)
    rescue Sequel::UniqueConstraintViolation => e
      if e.message.include?('phone')
        raise ValidationError, 'El teléfono ya está registrado'
      elsif e.message.include?('email')
        raise ValidationError, 'El email ya está registrado'
      end
      raise ValidationError, 'Error de validación: datos duplicados'
    end

    def login(phone, password)
      Utils::Validators.validate!(Utils::Validators::UserLogin, {
        phone: phone,
        password: password
      })

      user = @user_dao.search_by_phone(phone)
      raise AuthenticationError, 'Credenciales inválidas' unless user
      raise AuthenticationError, 'Credenciales inválidas' unless user.verify_password(password)

      token = Utils::JwtAuth.encode(user_id: user.user_id, roll: user.roll)
      user.to_hash.merge(token: token)
    end

    def update(user_id, name, phone, password = nil)
      Utils::Validators.validate!(Utils::Validators::UserUpdate, {
        user_id: user_id,
        name: name,
        phone: phone,
        password: password || 'temp' # password is optional for update
      })

      user = @user_dao.search(user_id)
      raise NotFoundError, "El usuario no existe: #{user_id}" unless user

      @user_dao.update(user_id, name, phone, password)
      updated_user = @user_dao.search(user_id)
      updated_user.to_hash
    end

    def delete(user_id)
      user = @user_dao.search_admin(user_id)
      raise NotFoundError, "El usuario no existe: #{user_id}" unless user

      DAO::AdDAO.new.delete_all_ads(user_id)
      @user_dao.delete(user_id)
      { success: true }
    end

    def desactive(user_id)
      user = @user_dao.search(user_id)
      raise NotFoundError, "El usuario no existe: #{user_id}" unless user

      @user_dao.inactive(user_id)
      { success: true }
    end

    def active(user_id)
      user = @user_dao.search_admin(user_id)
      raise NotFoundError, "El usuario no existe: #{user_id}" unless user

      @user_dao.active(user_id)
      { success: true }
    end

    # Find user by ID from token payload (for auth middleware)
    def find_by_id(user_id)
      @user_dao.search_admin(user_id)
    end

    # Custom error classes
    class ValidationError < StandardError; end
    class AuthenticationError < StandardError; end
    class NotFoundError < StandardError; end
  end
end