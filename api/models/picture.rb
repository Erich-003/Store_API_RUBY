# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  # Route sequel model
  class Picture < Sequel::Model(Services[:database][:pictures])
    unrestrict_primary_key
    many_to_one(:announcements)
  end
end
