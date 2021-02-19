# frozen_string_literal: true

require './api/business/pictures'

module Routes
  module V1
    module Endpoints
      # Endpoints related to charges operations
      class Pictures < Grape::API
        resource :pictures do
          desc 'Add new picture' do
            detail 'Add new picture'
          end
          params do
            requires :base64,
                     type: String,
                     allow_blank: false
            requires :announcement_id,
                     type: Integer,
                     allow_blank: false
          end
          post do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Pictures.instance.add_picture(params)
            }
          end

          desc 'search picture by id' do
            detail 'search picture by id'
          end
          params do
            requires :picture_id,
                     type: Integer,
                     allow_blank: false
          end
          get do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Pictures.instance.search_by_announcement(params[:picture_id])
            }
          end

          desc 'update' do
            detail 'update'
          end
          params do
            requires :picture_id,
                     type: Integer,
                     allow_blank: false
            requires :base64,
                     type: String,
                     allow_blank: false
          end
          patch do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Pictures.instance.update(params)
            }
          end
        end
      end
    end
  end
end
