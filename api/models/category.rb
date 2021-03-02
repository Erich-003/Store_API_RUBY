# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  # Route sequel model
  class Category < Sequel::Model(Services[:database][:categories])
    unrestrict_primary_key
    one_to_many :announcements, key: :category_id
  end
end
