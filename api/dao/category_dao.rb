# frozen_string_literal: true

require './api/models/category'

module DAO
  # DAO Class to manage tracks
  class CategoryDAO
    include Singleton

    def add(name, parent_id)
        model.insert(
          name: name,
          parent_id: parent_id
        )
    end

    def search(category_id)
        model.find(category_id: category_id, active: true, parent_id: 0)
    end

    def search_subcategory(category_id)
        model.where(parent_id: category_id, active: true).all
    end

    def search_admin(category_id)
        model.find(category_id: category_id)
    end

    def show_all_categories
      model.where(active: true, parent_id: 0).all
    end

    def inactive(category_id)
      model.where(category_id: category_id, active: true).update(active: false)
    end
    def active(category_id)
      model.where(category_id: category_id, active: false).update(active: true)
    end

    def delete(category_id)
      model.where(category_id: category_id).delete
    end

    private

    def model
      Models::Category
    end
  end
end
