# frozen_string_literal: true

require './api/business/ads'
require './api/utils/validators'

module Routes
  module V1
    module Endpoints
      # Endpoints related to ads operations
      class Ads < Grape::API
        resource :ads do
          desc 'Create new ad' do
            detail 'Create a new advertisement'
          end
          params do
            requires :name, type: String, desc: 'Ad title', allow_blank: false
            requires :price, type: BigDecimal, desc: 'Ad price', allow_blank: false
            requires :description, type: String, desc: 'Ad description', allow_blank: false
            requires :status, type: String, desc: 'Ad status', values: %w[Se\ vende Se\ alquila Vendido Alquilado Reservado], allow_blank: false
            requires :category_id, type: Integer, desc: 'Category ID', allow_blank: false
            requires :town_id, type: Integer, desc: 'Town ID', allow_blank: false
            optional :images, type: Array[String], desc: 'Base64 encoded images'
          end
          post do
            business = Business::Ads.new
            ad_id = business.add(
              params[:name],
              params[:price],
              params[:description],
              params[:status],
              current_user_id, # Use authenticated user
              params[:category_id],
              params[:town_id],
              params[:images] || []
            )
            {
              status: 'success',
              message: 'Anuncio creado',
              code: 'OK',
              data: { ad_id: ad_id }
            }
          rescue Business::Ads::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          rescue Utils::Validators::ValidationError => e
            error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
          end

          desc 'List ads with filters' do
            detail 'Get paginated list of ads with optional filters'
          end
          params do
            optional :text, type: String, desc: 'Search text in name/description'
            optional :status, type: String, desc: 'Filter by status', values: %w[Se\ vende Se\ alquila Vendido Alquilado Reservado]
            optional :min_price, type: BigDecimal, desc: 'Minimum price'
            optional :max_price, type: BigDecimal, desc: 'Maximum price'
            optional :category_id, type: Integer, desc: 'Category ID'
            optional :town_id, type: Integer, desc: 'Town ID'
            optional :user_id, type: Integer, desc: 'User ID (admin only)'
          end
          get do
            # Only admin can filter by other users' ads
            filters = params.dup
            filters.delete(:user_id) unless admin?
            filters[:user_id] = current_user_id unless admin?

            business = Business::Ads.new
            ads = business.show(filters)
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: ads
            }
          end

          desc 'Get ad by ID' do
            detail 'Get single ad details'
          end
          params do
            requires :id, type: Integer, desc: 'Ad ID', allow_blank: false
          end
          get ':id' do
            business = Business::Ads.new
            ad = business.search(params[:id])
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: ad
            }
          rescue Business::Ads::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          end

          desc 'Search ads by name' do
            detail 'Search ads by name (partial match)'
          end
          params do
            requires :name, type: String, desc: 'Ad name to search', allow_blank: false
          end
          get :search do
            business = Business::Ads.new
            ads = business.search_by_name(params[:name])
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: ads
            }
          rescue Business::Ads::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          end

          desc 'Update ad' do
            detail 'Update existing ad (owner or admin)'
          end
          params do
            requires :id, type: Integer, desc: 'Ad ID', allow_blank: false
            optional :images, type: Array[String], desc: 'Base64 encoded images'
            requires :name, type: String, desc: 'Ad title', allow_blank: false
            requires :price, type: BigDecimal, desc: 'Ad price', allow_blank: false
            requires :description, type: String, desc: 'Ad description', allow_blank: false
            requires :status, type: String, desc: 'Ad status', values: %w[Se\ vende Se\ alquila Vendido Alquilado Reservado], allow_blank: false
            requires :category_id, type: Integer, desc: 'Category ID', allow_blank: false
            requires :town_id, type: Integer, desc: 'Town ID', allow_blank: false
          end
          patch ':id' do
            business = Business::Ads.new
            ad = business.search(params[:id])

            # Check ownership
            unless admin? || ad[:contact][:id] == current_user_id
              error!({ status: 'fail', message: 'No autorizado', code: 'FORBIDDEN' }, 403)
            end

            business.update(
              params[:id],
              params[:name],
              params[:price],
              params[:description],
              params[:status],
              params[:category_id],
              params[:town_id],
              params[:images] || []
            )
            {
              status: 'success',
              message: 'Anuncio actualizado',
              code: 'OK',
              data: { success: true }
            }
          rescue Business::Ads::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          rescue Utils::Validators::ValidationError => e
            error!({ status: 'fail', message: e.message, code: 'VALIDATION_ERROR' }, 400)
          end

          desc 'Delete ad' do
            detail 'Delete ad (owner or admin)'
          end
          params do
            requires :id, type: Integer, desc: 'Ad ID', allow_blank: false
          end
          delete ':id' do
            business = Business::Ads.new
            ad = business.search(params[:id])

            # Check ownership
            unless admin? || ad[:contact][:id] == current_user_id
              error!({ status: 'fail', message: 'No autorizado', code: 'FORBIDDEN' }, 403)
            end

            business.delete(params[:id])
            {
              status: 'success',
              message: 'Anuncio eliminado',
              code: 'OK',
              data: { success: true }
            }
          rescue Business::Ads::NotFoundError => e
            error!({ status: 'fail', message: e.message, code: 'NOT_FOUND' }, 404)
          end
        end
      end
    end
  end
end