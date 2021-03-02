# frozen_string_literal: true

require './api/business/announcements'

module Routes
  module V1
    module Endpoints
      # Endpoints related to charges operations
      class Announcements < Grape::API
        resource :announcements do
          desc 'Add new announcement' do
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
              data: Business::Announcements.instance.add_announcement(params)
            }
          end

          desc 'show all announcements' do
            detail 'show all announcements'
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
              data: Business::Announcements.instance.show_all_announcements(params)
            }
          end

          desc 'search announcement by id' do
            detail 'search announcement by id'
          end
          params do
            requires :announcement_id,
                     type: Integer,
                     allow_blank: false
          end
          get :id do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Announcements.instance.search(params[:announcement_id])
            }
          end

          desc 'search announcement by user id' do
            detail 'search announcement by user id'
          end
          params do
            requires :user_id,
                     type: Integer,
                     allow_blank: false
          end
          get :user do
            data = Business::Announcements.instance.search_by_user(params[:user_id])
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: data
            }
          end

          desc 'search announcement by category id' do
            detail 'search announcement by category id'
          end
          params do
            requires :category_id,
                     type: Integer,
                     allow_blank: false
          end
          get :category do
            data = Business::Announcements.instance.search_by_category(params[:category_id])
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: data
            }
          end

          desc 'search announcement by town id' do
            detail 'search announcement by town id'
          end
          params do
            requires :town_id,
                     type: Integer,
                     allow_blank: false
          end
          get :town do
            data = Business::Announcements.instance.search_by_town(params[:town_id])
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: data
            }
          end

          desc 'update' do
            detail 'update'
          end
          params do
            requires :announcement_id,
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

          desc 'delete announcement' do
            detail 'delete announcement'
          end
          params do
            requires :announcement_id,
                     type: Integer,
                     allow_blank: false
          end
          delete do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Announcements.instance.delete(params[:announcement_id])
            }
          end
        end
      end
    end
  end
end
