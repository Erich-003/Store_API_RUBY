# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  # Route sequel model
  class State < Sequel::Model(Services[:database][:states])
    unrestrict_primary_key
    one_to_many(:towns)
  end
end
