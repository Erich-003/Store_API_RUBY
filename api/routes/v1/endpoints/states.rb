# frozen_string_literal: true

require './api/business/states'

module Routes
  module V1
    module Endpoints
      # Endpoints related to charges operations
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
              data: Business::States.instance.show_all_states
            }
          end

          desc 'Search state' do
            detail 'Search state'
          end
          params do
            requires :state_id,
                     type: Integer,
                     allow_blank: false
          end
          get :id do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::States.instance.search(params[:state_id])
            }
          end

          desc 'desactive state' do
            detail 'desactive state'
          end
          params do
            requires :state_id,
                     type: Integer,
                     allow_blank: false
          end
          patch :desactive do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::States.instance.desactive(params[:state_id])
            }
          end

          desc 'active state' do
            detail 'active state'
          end
          params do
            requires :state_id,
                     type: Integer,
                     allow_blank: false
          end
          patch :active do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::States.instance.active(params[:state_id])
            }
          end
        end
      end
    end
  end
end
