# frozen_string_literal: true

require './api/business/categories'

module Routes
  module V1
    module Endpoints
      # Endpoints related to charges operations
      class Categories < Grape::API
        resource :categories do

          desc 'Add new category' do
            detail 'Add new category'
          end
          params do
            requires :name,
                     type: String,
                     allow_blank: false
            requires :parent_id,
                     type: Integer,
                     allow_blank: false
          end
          post do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Categories.instance.add_category(params[:name], params[:parent_id])
            }
          end

          desc 'show all categories' do
            detail 'show all categories'
          end
          get :show_all do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Categories.instance.show_all_categories
            }
          end

          desc 'Search category' do
            detail 'Search category'
          end
          params do
            requires :category_id,
                     type: Integer,
                     allow_blank: false
          end
          get do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Categories.instance.search(params[:category_id])
            }
          end

          desc 'Search subcategory' do
            detail 'Search subcategory'
          end
          params do
            requires :category_id,
                     type: Integer,
                     allow_blank: false
          end
          get :sub do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Categories.instance.search_subcategory(params[:category_id])
            }
          end

          desc 'desactive category' do
            detail 'desactive category'
          end
          params do
            requires :category_id,
                     type: Integer,
                     allow_blank: false
          end
          patch :desactive do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Categories.instance.desactive(params[:category_id])
            }
          end

          desc 'active category' do
            detail 'active category'
          end
          params do
            requires :category_id,
                     type: Integer,
                     allow_blank: false
          end
          patch :active do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Categories.instance.active(params[:category_id])
            }
          end

          desc 'delete category' do
            detail 'delete category'
          end
          params do
            requires :category_id,
                     type: Integer,
                     allow_blank: false
          end
          delete do
            {
              status: 'success',
              message: 'OK',
              code: 'OK',
              data: Business::Categories.instance.delete(params[:category_id])
            }
          end
        end
      end
    end
  end
end
