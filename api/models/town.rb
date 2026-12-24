# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  class Town < Sequel::Model(Services[:database][:towns])
    unrestrict_primary_key
    plugin :timestamps, update_on_create: true, create: :created_at, update: :updated_at
    many_to_one :state, key: :state_id
    one_to_many :ads, key: :town_id
  end
end