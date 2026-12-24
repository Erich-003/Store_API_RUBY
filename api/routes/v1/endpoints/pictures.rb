# frozen_string_literal: true

require './api/business/pictures'

module Routes
  module V1
    module Endpoints
      class Pictures < Grape::API
        helpers do
          def authorize_ad_owner!(ad)
            return if admin? || ad.user_id == current_user_id

            error!({ status: 'fail', message: 'No autorizado', code: 'FORBIDDEN' }, 403)
          end
        end

        resource :pictures do
          desc 'Add new picture' do
            detail 'Add new picture to an ad owned by the current user'
          end
          params do
            requires :base64, type: String, allow_blank: false
            requires :ad_id, type: Integer, allow_blank: false
          end
          post do
            reject_privilege_fields!(:user_id, :roll, :role)
            business = Business::Pictures.new
            authorize_ad_owner!(business.ad_by_id(params[:ad_id]))
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: business.add_picture(params)
            }
          end

          desc 'search picture by id' do
            detail 'search picture by picture_id, or list pictures for ad_id'
          end
          params do
            optional :picture_id, type: Integer
            optional :ad_id, type: Integer
          end
          get do
            business = Business::Pictures.new
            if params[:picture_id]
              ad = business.ad_for_picture(params[:picture_id])
              authorize_ad_owner!(ad)
              data = business.search(params[:picture_id])
            elsif params[:ad_id]
              authorize_ad_owner!(business.ad_by_id(params[:ad_id]))
              data = business.search_by_ad(params[:ad_id])
            else
              error!({ status: 'fail', message: 'picture_id o ad_id es requerido', code: 'VALIDATION_ERROR' }, 400)
            end

            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: data
            }
          end

          desc 'update' do
            detail 'update picture (owner or admin)'
          end
          params do
            requires :picture_id, type: Integer, allow_blank: false
            requires :base64, type: String, allow_blank: false
          end
          patch do
            reject_privilege_fields!(:user_id, :ad_id, :roll, :role)
            business = Business::Pictures.new
            authorize_ad_owner!(business.ad_for_picture(params[:picture_id]))
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: business.update(params)
            }
          end
        end
      end
    end
  end
end
