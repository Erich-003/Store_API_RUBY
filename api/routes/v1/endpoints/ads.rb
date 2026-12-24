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
            reject_privilege_fields!(:user_id, :roll, :role)
            business = Business::Ads.new
            ad_id = business.add(
              params[:name],
              params[:price],
              params[:description],
              params[:status],
              current_user_id,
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
          end

          desc 'List ads with filters' do
            detail 'Get list of ads with optional filters'
          end
          params do
            optional :text, type: String, desc: 'Search text in name/description'
            optional :status, type: String, desc: 'Filter by status', values: %w[Se\ vende Se\ alquila Vendido Alquilado Reservado]
            optional :min_price, type: BigDecimal, desc: 'Minimum price'
            optional :max_price, type: BigDecimal, desc: 'Maximum price'
            optional :category_id, type: Integer, desc: 'Category ID'
            optional :town_id, type: Integer, desc: 'Town ID'
            optional :state_id, type: Integer, desc: 'Province ID'
            optional :user_id, type: Integer, desc: 'User ID (admin only)'
            optional :page, type: Integer, desc: 'Page number'
            optional :per_page, type: Integer, desc: 'Results per page'
          end
          get do
            filters = params.dup
            filters.delete(:user_id) unless admin?

            business = Business::Ads.new
            ads = business.show(filters, catalog_only: !admin?)
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: ads
            }
          end

          desc 'Search ads by name' do
            detail 'Search ads by name (partial match)'
          end
          params do
            requires :name, type: String, desc: 'Ad name to search', allow_blank: false
          end
          get :search do
            business = Business::Ads.new
            ads = business.search_by_name(params[:name], nil, catalog_only: !admin?)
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
            ad = business.search(
              params[:id],
              catalog_only: true,
              viewer_id: current_user_id,
              viewer_admin: admin?
            )
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: ad
            }
          end

          desc 'Update ad' do
            detail 'Update existing ad (owner or admin)'
          end
          params do
            requires :id, type: Integer, desc: 'Ad ID', allow_blank: false
            optional :images, type: Array[String], desc: 'Base64 encoded images. Omit to keep existing images; send [] to delete them'
            requires :name, type: String, desc: 'Ad title', allow_blank: false
            requires :price, type: BigDecimal, desc: 'Ad price', allow_blank: false
            requires :description, type: String, desc: 'Ad description', allow_blank: false
            requires :status, type: String, desc: 'Ad status', values: %w[Se\ vende Se\ alquila Vendido Alquilado Reservado], allow_blank: false
            requires :category_id, type: Integer, desc: 'Category ID', allow_blank: false
            requires :town_id, type: Integer, desc: 'Town ID', allow_blank: false
          end
          patch ':id' do
            reject_privilege_fields!(:user_id, :roll, :role)
            business = Business::Ads.new
            ad = business.search(params[:id])
            require_owner_or_admin!(ad[:contact][:id])

            images = params.key?(:images) ? (params[:images] || []) : nil
            business.update(
              params[:id],
              params[:name],
              params[:price],
              params[:description],
              params[:status],
              params[:category_id],
              params[:town_id],
              images
            )
            {
              status: 'success',
              message: 'Anuncio actualizado',
              code: 'OK',
              data: { success: true }
            }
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
            require_owner_or_admin!(ad[:contact][:id])

            business.delete(params[:id])
            {
              status: 'success',
              message: 'Anuncio eliminado',
              code: 'OK',
              data: { success: true }
            }
          end
        end
      end
    end
  end
end
