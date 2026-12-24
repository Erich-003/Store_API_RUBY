# frozen_string_literal: true

require './api/business/states'

module Routes
  module V1
    module Endpoints
      class States < Grape::API
        resource :states do
          desc 'show all state' do
            detail 'show all state'
          end
          get do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::States.new.show_all_states
            }
          end

          desc 'Search state' do
            detail 'Search state'
          end
          params do
            requires :state_id, type: Integer, allow_blank: false
          end
          get :id do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::States.new.search(params[:state_id])
            }
          end

          desc 'desactive state' do
            detail 'desactive state (admin only)'
          end
          params do
            requires :state_id, type: Integer, allow_blank: false
          end
          patch :desactive do
            require_admin!
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::States.new.desactive(params[:state_id])
            }
          end

          desc 'active state' do
            detail 'active state (admin only)'
          end
          params do
            requires :state_id, type: Integer, allow_blank: false
          end
          patch :active do
            require_admin!
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::States.new.active(params[:state_id])
            }
          end
        end
      end
    end
  end
end
