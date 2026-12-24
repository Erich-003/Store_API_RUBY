# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  class State < Sequel::Model(Services[:database][:states])
    unrestrict_primary_key
    plugin :timestamps, update_on_create: true, create: :created_at, update: :updated_at
    one_to_many :towns, key: :state_id
  end
end