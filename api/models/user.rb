# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  # Route sequel model
  class User < Sequel::Model(Services[:database][:users])
    unrestrict_primary_key
    one_to_many :announcements, key: :user_id
  end
end
