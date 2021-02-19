# frozen_string_literal: true

require './api/dao/user_dao'
require './api/models/announcement'

module Business
  class Users
    include Singleton

    def add_user(name, phone, email, code, roll)
      # name = params[:name] 
      # phone = params[:phone] 
      # email = params[:email] 
      # code = params[:code] 
      # roll = [:roll]
      # add comment erito traga bolsa
      
      roll = 'user' unless roll
      begin
        user_id = DAO::UserDAO.instance.add(name, phone, email, code, roll)
        user = DAO::UserDAO.instance.search(user_id)
        user.to_hash
      rescue => exception
        raise 'el tel ya existe'
      end
    end

    def login(phone, code)
      # phone = [:phone] 
      # code = [:code]
      user = DAO::UserDAO.instance.search_by_phone(phone)
      raise "El usuario no existe: #{phone}" unless user
      raise "el codigo es incorrecto: #{code}" unless user.code==code
      
      user.to_hash
    end

    def update(params)
      user_id = params[:user_id] 
      name = params[:name] 
      phone = params[:phone] 
      code = params[:code]
      user = DAO::UserDAO.instance.search(user_id)
      raise "El usuario no existe: #{user_id}" unless user

      DAO::UserDAO.instance.update(user_id, name, phone, code)
    end

    def delete(user_id)
      user = DAO::UserDAO.instance.search(user_id)
      raise "El usuario no existe: #{user_id}" unless user

      DAO::AnnouncementDAO.instance.delete_all_announcements(user_id)
      DAO::UserDAO.instance.delete(user_id)
    end

    def desactive(user_id)
      user = DAO::UserDAO.instance.search(user_id)
      raise "El usuario no existe: #{user_id}" unless user

      DAO::UserDAO.instance.inactive(user_id)
    end

    def active(user_id)
      user = DAO::UserDAO.instance.search_admin(user_id)
      raise "El usuario no existe: #{user_id}" unless user

      DAO::UserDAO.instance.active(user_id)
    end
  end
end
