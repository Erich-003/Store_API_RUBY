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
            optional :roll, type: String, desc: 'User role (user/admin)', values: %w[user admin]
          end
          post do
            business = Business::Users.new
            result = business.add_user(
              params[:name],
              params[:phone],
              params[:email],
              params[:password],
              params[:roll]
            )
            {
              status: 'success',
              message: 'Usuario creado correctamente',
              code: 'OK',
              data: result
            }
          rescue Business::Users::ValidationError => e
            error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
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
          rescue Business::Users::AuthenticationError => e
            error!({ status: 'fail', message: e.message, code: 'UNAUTHORIZED' }, 401)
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
            # Use current_user from auth middleware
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
          rescue Business::Users::ValidationError => e
            error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
          rescue Business::Users::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          end

          desc 'Delete user' do
            detail 'Delete user (admin only or own account)'
          end
          params do
            requires :user_id, type: Integer, desc: 'User ID to delete', allow_blank: false
          end
          delete do
            # Check authorization: admin or own account
            unless admin? || current_user_id == params[:user_id]
              error!({ status: 'fail', message: 'No autorizado', code: 'FORBIDDEN' }, 403)
            end

            business = Business::Users.new
            result = business.delete(params[:user_id])
            {
              status: 'success',
              message: 'Usuario eliminado',
              code: 'OK',
              data: result
            }
          rescue Business::Users::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          end

          desc 'Deactivate user' do
            detail 'Deactivate user (admin only)'
          end
          params do
            requires :user_id, type: Integer, desc: 'User ID to deactivate', allow_blank: false
          end
          patch :deactivate do
            unless admin?
              error!({ status: 'fail', message: 'Solo administradores', code: 'FORBIDDEN' }, 403)
            end

            business = Business::Users.new
            result = business.desactive(params[:user_id])
            {
              status: 'success',
              message: 'Usuario desactivado',
              code: 'OK',
              data: result
            }
          rescue Business::Users::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          end

          desc 'Activate user' do
            detail 'Activate user (admin only)'
          end
          params do
            requires :user_id, type: Integer, desc: 'User ID to activate', allow_blank: false
          end
          patch :activate do
            unless admin?
              error!({ status: 'fail', message: 'Solo administradores', code: 'FORBIDDEN' }, 403)
            end

            business = Business::Users.new
            result = business.active(params[:user_id])
            {
              status: 'success',
              message: 'Usuario activado',
              code: 'OK',
              data: result
            }
          rescue Business::Users::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          end
        end
      end
    end
  end
end