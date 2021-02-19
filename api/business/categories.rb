# frozen_string_literal: true

require './api/dao/category_dao'

module Business
  class Categories
    include Singleton

    def add_category(name, parent_id)
      # name = [:name] 
      # parent_id = [:parent_id]
      DAO::CategoryDAO.instance.add(name, parent_id)
    end

    def show_all_categories
      todos = DAO::CategoryDAO.instance.show_all_categories
      todos.map do |category|
        category.to_hash
      end
    end

    def search(category_id)
        category = DAO::CategoryDAO.instance.search(category_id)
        raise "La categoria no existe: #{category_id}" unless category
        category.to_hash
    end

    def search_subcategory(category_id)
        category = DAO::CategoryDAO.instance.search(category_id)
        raise "La categoria no existe: #{category_id}" unless category
        categories = DAO::CategoryDAO.instance.search_subcategory(category_id)
        categories.map do |category|
          category.to_hash
        end
    end
    
    def desactive(category_id)
      category = DAO::CategoryDAO.instance.search(category_id)
      raise "El usuario no existe: #{category_id}" unless category

      DAO::CategoryDAO.instance.inactive(category_id)
    end

    def active(category_id)
      category = DAO::CategoryDAO.instance.search_admin(category_id)
      raise "El usuario no existe: #{category_id}" unless category

      DAO::CategoryDAO.instance.active(category_id)
    end

    def delete(category_id)
      category = DAO::CategoryDAO.instance.search(category_id)
      raise "El categoryo no existe: #{category_id}" unless category

      DAO::CategoryDAO.instance.delete(category_id)
    end
  end
end
