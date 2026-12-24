# frozen_string_literal: true

require './api/dao/category_dao'
require './api/utils/validators'

module Business
  class Categories
    def initialize(category_dao = DAO::CategoryDAO.new)
      @category_dao = category_dao
    end

    def add_category(name, parent_id)
      parent_id = 0 if parent_id.nil?
      if parent_id.to_i.positive?
        parent = @category_dao.search_admin(parent_id)
        raise NotFoundError, "La categoria padre no existe: #{parent_id}" unless parent
      end

      @category_dao.add(name, parent_id)
    rescue Sequel::ForeignKeyConstraintViolation
      raise ConflictError, 'La categoria padre no existe'
    end

    def show_all_categories
      @category_dao.show_all_categories.map(&:to_hash)
    end

    def search(category_id)
      Utils::Validators.validate_id!(category_id)
      category = @category_dao.search(category_id)
      raise NotFoundError, "La categoria no existe: #{category_id}" unless category

      category.to_hash
    end

    def search_subcategory(category_id)
      Utils::Validators.validate_id!(category_id)
      category = @category_dao.search(category_id)
      raise NotFoundError, "La categoria no existe: #{category_id}" unless category

      @category_dao.search_subcategory(category_id).map(&:to_hash)
    end

    def desactive(category_id)
      Utils::Validators.validate_id!(category_id)
      category = @category_dao.search(category_id)
      raise NotFoundError, "La categoria no existe: #{category_id}" unless category

      @category_dao.inactive(category_id)
    end

    def active(category_id)
      Utils::Validators.validate_id!(category_id)
      category = @category_dao.search_admin(category_id)
      raise NotFoundError, "La categoria no existe: #{category_id}" unless category

      @category_dao.active(category_id)
    end

    def delete(category_id)
      Utils::Validators.validate_id!(category_id)
      category = @category_dao.search_admin(category_id)
      raise NotFoundError, "La categoria no existe: #{category_id}" unless category

      if @category_dao.children_count(category_id).positive?
        raise ConflictError, 'No se puede eliminar una categoria con subcategorias'
      end
      if @category_dao.ads_count(category_id).positive?
        raise ConflictError, 'No se puede eliminar una categoria con anuncios asociados'
      end

      @category_dao.delete(category_id)
    rescue Sequel::ForeignKeyConstraintViolation
      raise ConflictError, 'No se puede eliminar la categoria porque esta en uso'
    end

    class NotFoundError < StandardError; end
    class ConflictError < StandardError; end
  end
end
