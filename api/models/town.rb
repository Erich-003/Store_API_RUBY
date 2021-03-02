# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  # Route sequel model
  class Town < Sequel::Model(Services[:database][:towns])
    unrestrict_primary_key
    many_to_one(:states)
    one_to_many :announcements, key: :town_id
  end
end
