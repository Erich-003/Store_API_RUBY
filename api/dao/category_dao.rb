# frozen_string_literal: true

require './api/models/category'
require './api/utils/validators'

module DAO
  # DAO Class to manage categories
  class CategoryDAO
    def add(name, parent_id)
      Utils::Validators.validate!(Utils::Validators::CategoryCreate, {
        name: name,
        parent_id: parent_id
      })

      model.insert(
        name: name,
        parent_id: normalize_parent_id(parent_id)
      )
    end

    def search(category_id)
      model.find(category_id: category_id, active: true)
    end

    def search_subcategory(category_id)
      model.where(parent_id: category_id, active: true).all
    end

    def search_admin(category_id)
      model.find(category_id: category_id)
    end

    def show_all_categories
      model.where(active: true, parent_id: nil).all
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

    def children_count(category_id)
      model.where(parent_id: category_id).count
    end

    def ads_count(category_id)
      Services[:database][:ads].where(category_id: category_id).count
    end

    private

    def model
      Models::Category
    end

    def normalize_parent_id(parent_id)
      return nil if parent_id.nil? || parent_id.to_i.zero?

      parent_id
    end
  end
end
