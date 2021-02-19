# frozen_string_literal: true

require './api/business/towns'

module Routes
  module V1
    module Endpoints
      # Endpoints related to charges operations
      class Towns < Grape::API
        resource :towns do

          desc 'show all towns' do
            detail 'show all towns'
          end
          get do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Towns.instance.show_all_towns
            }
          end

          desc 'search by state' do
            detail 'search by state'
          end
          params do
            requires :state_id,
                     type: Integer,
                     allow_blank: false
          end
          get :state do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Towns.instance.search_by_state(params[:state_id])
            }
          end

          desc 'search town' do
            detail 'search town'
          end
          params do
            requires :town_id,
                     type: Integer,
                     allow_blank: false
          end
          get :town do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Towns.instance.search(params[:town_id])
            }
          end

          desc 'desactive town' do
            detail 'desactive town'
          end
          params do
            requires :town_id,
                     type: Integer,
                     allow_blank: false
          end
          patch :desactive do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Towns.instance.desactive(params[:town_id])
            }
          end

          desc 'active town' do
            detail 'active town'
          end
          params do
            requires :town_id,
                     type: Integer,
                     allow_blank: false
          end
          patch :active do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Towns.instance.active(params[:town_id])
            }
          end
        end
      end
    end
  end
end
