# frozen_string_literal: true

require './api/business/announcements'

module Routes
  module V1
    module Endpoints
      # Endpoints related to charges operations
      class Announcements < Grape::API
        resource :announcements do
          desc 'Add new ad' do
            detail 'Add new announcement'
          end
          params do
            requires :name,
                     type: String,
                     allow_blank: false
            requires :price,
                     type: BigDecimal,
                     allow_blank: false
            requires :description,
                     type: String,
                     allow_blank: false
            requires :status,
                     type: String,
                     allow_blank: false
            requires  :user_id,
                      type: Integer,
                      allow_blank: false
            requires  :category_id,
                      type: Integer,
                      allow_blank: false
            requires  :town_id,
                      type: Integer,
                      allow_blank: false
            optional  :images,
                      type: Array
          end
          post do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Announcements.instance.add(params)
            }
          end

          desc 'show all ads' do
            detail 'show all ads'
          end
          params do
            optional :text,
                     type: String,
                     desc: 'Status',
                     allow_blank: false
            optional :status,
                     type: String,
                     desc: 'Status',
                     allow_blank: false
            optional :min_price,
                     type: Integer,
                     desc: 'Minimun price',
                     allow_blank: false
            optional :max_price,
                     type: Integer,
                     desc: 'Maximun price',
                     allow_blank: false
            optional :category_id,
                     type: Integer,
                     desc: 'Category id',
                     allow_blank: false
            optional :town_id,
                     type: Integer,
                     desc: 'Town id',
                     allow_blank: false
            optional :user_id,
                     type: Integer,
                     desc: 'User id',
                     allow_blank: false
          end
          get do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Announcements.instance.show(params)
            }
          end

          desc 'search ad by id' do
            detail 'search ad by id'
          end
          params do
            requires :ad_id,
                     type: Integer,
                     allow_blank: false
          end
          get :id do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Announcements.instance.search(params[:ad_id])
            }
          end

          desc 'Update ad' do
            detail 'Update ad'
          end
          params do
            requires :ad_id,
                     type: Integer,
                     allow_blank: false
            optional :images,
                     type: Array
            requires :name,
                     type: String,
                     allow_blank: false
            requires :price,
                     type: BigDecimal,
                     allow_blank: false
            requires :description,
                     type: String,
                     allow_blank: false
            requires :status,
                     type: String,
                     allow_blank: false
            requires :category_id,
                     type: Integer,
                     allow_blank: false
            requires :town_id,
                     type: Integer,
                     allow_blank: false
          end
          patch do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Announcements.instance.update(params)
            }
          end

          desc 'Delete ad' do
            detail 'Delete ad'
          end
          params do
            requires :ad_id,
                     type: Integer,
                     allow_blank: false
          end
          delete do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Announcements.instance.delete(params[:ad_id])
            }
          end
        end
      end
    end
  end
end
