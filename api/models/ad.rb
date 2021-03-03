# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  # Route sequel model
  class Ad < Sequel::Model(Services[:database][:ads])
    unrestrict_primary_key
    many_to_one :user, key: :user_id
    many_to_one :category, key: :category_id
    many_to_one :town, key: :town_id
    one_to_many :pictures
  end
end
