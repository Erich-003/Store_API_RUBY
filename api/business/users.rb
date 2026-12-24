# frozen_string_literal: true

require './api/dao/user_dao'
require './api/dao/ad_dao'
require './api/dao/picture_dao'
require './api/models/ad'
require './api/utils/jwt_auth'
require './api/utils/validators'

module Business
  class Users
    def initialize(user_dao = DAO::UserDAO.new, ad_dao = DAO::AdDAO.new, picture_dao = DAO::PictureDAO.new)
      @user_dao = user_dao
      @ad_dao = ad_dao
      @picture_dao = picture_dao
    end

    def add_user(name, phone, email, password, _roll = 'user')
      # Public registration always creates role user. Callers cannot choose admin.
      actual_roll = 'user'

      Utils::Validators.validate!(Utils::Validators::UserRegistration, {
        name: name,
        phone: phone,
        email: email,
        password: password
      })

      user_id = @user_dao.add(name, phone, email, password, actual_roll)
      user = @user_dao.search(user_id)

      token = Utils::JwtAuth.encode(user_id: user.user_id, roll: user.roll)

      user.to_hash.merge(token: token)
    rescue Sequel::UniqueConstraintViolation => e
      if e.message.include?('phone')
        raise ConflictError, 'El teléfono ya está registrado'
      elsif e.message.include?('email')
        raise ConflictError, 'El email ya está registrado'
      end
      raise ConflictError, 'Error de validación: datos duplicados'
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
      Utils::Validators.validate_id!(user_id)
      payload = {
        user_id: user_id,
        name: name,
        phone: phone
      }
      payload[:password] = password unless password.nil? || password.to_s.empty?

      Utils::Validators.validate!(Utils::Validators::UserUpdate, payload)

      user = @user_dao.search(user_id)
      raise NotFoundError, "El usuario no existe: #{user_id}" unless user

      @user_dao.update(user_id, name, phone, payload[:password])
      updated_user = @user_dao.search(user_id)
      updated_user.to_hash
    rescue Sequel::UniqueConstraintViolation => e
      if e.message.include?('phone')
        raise ConflictError, 'El teléfono ya está registrado'
      end
      raise ConflictError, 'Datos duplicados'
    end

    def delete(user_id)
      Utils::Validators.validate_id!(user_id)
      user = @user_dao.search_admin(user_id)
      raise NotFoundError, "El usuario no existe: #{user_id}" unless user

      @user_dao.db.transaction do
        ads = Models::Ad.where(user_id: user_id).all
        ads.each { |ad| @picture_dao.delete_all(ad.ad_id) }
        @ad_dao.delete_all_ads(user_id)
        @user_dao.delete(user_id)
      end
      { success: true }
    end

    def desactive(user_id)
      Utils::Validators.validate_id!(user_id)
      user = @user_dao.search(user_id)
      raise NotFoundError, "El usuario no existe: #{user_id}" unless user

      @user_dao.inactive(user_id)
      { success: true }
    end

    def active(user_id)
      Utils::Validators.validate_id!(user_id)
      user = @user_dao.search_admin(user_id)
      raise NotFoundError, "El usuario no existe: #{user_id}" unless user

      @user_dao.active(user_id)
      { success: true }
    end

    def find_by_id(user_id)
      @user_dao.search_admin(user_id)
    end

    class ValidationError < StandardError; end
    class AuthenticationError < StandardError; end
    class NotFoundError < StandardError; end
    class ConflictError < StandardError; end
  end
end
