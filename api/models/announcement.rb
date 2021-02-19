# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  # Route sequel model
  class Announcement < Sequel::Model(Services[:database][:announcements])
    unrestrict_primary_key
    many_to_one(:users)
    many_to_one(:categories)
    many_to_one(:towns)
    one_to_many(:pictures)
  end
end
