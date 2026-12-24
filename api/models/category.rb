# frozen_string_literal: true

require 'sequel'
require './api/tasks/services'

module Models
  class Category < Sequel::Model(Services[:database][:categories])
    unrestrict_primary_key
    plugin :timestamps, update_on_create: true, create: :created_at, update: :updated_at
    one_to_many :ads, key: :category_id
    many_to_one :parent, class: self, key: :parent_id
    one_to_many :children, class: self, key: :parent_id

    def to_hash
      {
        category_id: category_id,
        name: name,
        parent_id: parent_id || 0,
        active: active,
        created_at: created_at,
        updated_at: updated_at
      }
    end
  end
end
