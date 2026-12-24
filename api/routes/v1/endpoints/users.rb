# frozen_string_literal: true

require './api/business/users'
require './api/utils/validators'

module Routes
  module V1
    module Endpoints
      # Endpoints related to users operations
      class Users < Grape::API
        resource :users do
          desc 'Add new user' do
            detail 'Register a new user'
          end
          params do
            requires :name, type: String, desc: 'User full name', allow_blank: false
            requires :phone, type: String, desc: 'User phone number', allow_blank: false
            requires :email, type: String, desc: 'User email', allow_blank: false
            requires :password, type: String, desc: 'User password (min 4 chars)', allow_blank: false
          end
          post do
            reject_privilege_fields!(:roll, :role, :user_id, :active, :password_hash)
            business = Business::Users.new
            result = business.add_user(
              params[:name],
              params[:phone],
              params[:email],
              params[:password]
            )
            {
              status: 'success',
              message: 'Usuario creado correctamente',
              code: 'OK',
              data: result
            }
          end

          desc 'Login user' do
            detail 'Authenticate user and return JWT token'
          end
          params do
            requires :phone, type: String, desc: 'User phone number', allow_blank: false
            requires :password, type: String, desc: 'User password', allow_blank: false
          end
          post :login do
            business = Business::Users.new
            result = business.login(params[:phone], params[:password])
            {
              status: 'success',
              message: 'Login exitoso',
              code: 'OK',
              data: result
            }
          end

          desc 'Update user profile' do
            detail 'Update authenticated user profile'
          end
          params do
            requires :name, type: String, desc: 'User full name', allow_blank: false
            requires :phone, type: String, desc: 'User phone number', allow_blank: false
            optional :password, type: String, desc: 'New password (optional)', allow_blank: false
          end
          patch do
            reject_privilege_fields!(:roll, :role, :user_id, :active, :password_hash, :email)
            business = Business::Users.new
            result = business.update(
              current_user_id,
              params[:name],
              params[:phone],
              params[:password]
            )
            {
              status: 'success',
              message: 'Perfil actualizado',
              code: 'OK',
              data: result
            }
          end

          desc 'Delete user' do
            detail 'Delete own account, or any account when admin'
          end
          params do
            requires :user_id, type: Integer, desc: 'User ID to delete', allow_blank: false
          end
          delete do
            require_owner_or_admin!(params[:user_id])

            business = Business::Users.new
            result = business.delete(params[:user_id])
            {
              status: 'success',
              message: 'Usuario eliminado',
              code: 'OK',
              data: result
            }
          end

          desc 'Deactivate user' do
            detail 'Deactivate user (admin only)'
          end
          params do
            requires :user_id, type: Integer, desc: 'User ID to deactivate', allow_blank: false
          end
          patch :deactivate do
            require_admin!

            business = Business::Users.new
            result = business.desactive(params[:user_id])
            {
              status: 'success',
              message: 'Usuario desactivado',
              code: 'OK',
              data: result
            }
          end

          desc 'Activate user' do
            detail 'Activate user (admin only)'
          end
          params do
            requires :user_id, type: Integer, desc: 'User ID to activate', allow_blank: false
          end
          patch :activate do
            require_admin!

            business = Business::Users.new
            result = business.active(params[:user_id])
            {
              status: 'success',
              message: 'Usuario activado',
              code: 'OK',
              data: result
            }
          end
        end
      end
    end
  end
end
