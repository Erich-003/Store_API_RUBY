# frozen_string_literal: true

require './api/business/users'

module Routes
  module V1
    module Endpoints
      # Endpoints related to charges operations
      class Users < Grape::API
        resource :users do
          desc 'Add new user' do
            detail 'Add new user'
          end
          params do
            requires :name,
                     type: String,
                     desc: 'User personal full name',
                     allow_blank: false
            requires :phone,
                     type: String,
                     desc: 'User personal phone',
                     allow_blank: false
            requires :email,
                     type: String,
                     desc: 'User personal email',
                     allow_blank: false
            requires :code,
                     type: String,
                     desc: 'User personal code',
                     allow_blank: false
            optional :roll,
                     type: String,
                     desc: 'User personal roll'
          end
          post do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Users.instance.add_user(params[:name], params[:phone], params[:email], params[:code], params[:roll])
            }
          end

          desc 'Login user' do
            detail 'Login user'
          end
          params do
            requires :phone,
                     type: String,
                     desc: 'user phone',
                     allow_blank: false
            requires :code,
                     type: String,
                     desc: 'user code',
                     allow_blank: false
          end
          post :login do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
            data: Business::Users.instance.login(params[:phone], params[:code])
            }
          end

          desc 'update' do
            detail 'update'
          end
          params do
            requires :user_id,
                     type: Integer,
                     allow_blank: false
            requires :name,
                     type: String,
                     allow_blank: false
            requires :phone,
                     type: BigDecimal,
                     allow_blank: false
            requires :code,
                     type: String,
                     allow_blank: false
          end
          patch do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Users.instance.update(params)
            }
          end

          desc 'delete user' do
            detail 'delete user'
          end
          params do
            requires :user_id,
                     type: Integer,
                     allow_blank: false
          end
          delete do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Users.instance.delete(params[:user_id])
            }
          end

          desc 'desactive user' do
            detail 'desactive user'
          end
          params do
            requires :user_id,
                     type: Integer,
                     allow_blank: false
          end
          patch :desactive do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Users.instance.desactive(params[:user_id])
            }
          end

          desc 'active user' do
            detail 'active user'
          end
          params do
            requires :user_id,
                     type: Integer,
                     allow_blank: false
          end
          patch :active do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Users.instance.active(params[:user_id])
            }
          end
        end
      end
    end
  end
end
