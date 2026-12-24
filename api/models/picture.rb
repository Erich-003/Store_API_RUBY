# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  class Picture < Sequel::Model(Services[:database][:pictures])
    unrestrict_primary_key
    plugin :timestamps, update_on_create: true, create: :created_at, update: :updated_at
    many_to_one :ad, key: :ad_id
  end
end