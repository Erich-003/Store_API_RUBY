# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  class Category < Sequel::Model(Services[:database][:categories])
    unrestrict_primary_key
    plugin :timestamps, update_on_create: true, create: :created_at, update: :updated_at
    one_to_many :ads, key: :category_id
  end
end