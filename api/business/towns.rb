# frozen_string_literal: true

require './api/dao/town_dao'

module Business
  class Towns
    include Singleton

    def show_all_towns
      todos = DAO::TownDAO.instance.show_all_towns
      todos.map do |town|
        town.to_hash
      end
    end

    def search_by_state(state_id)
      state = DAO::StateDAO.instance.search(state_id)
      raise "El estado no existe: #{state_id}" unless state
      state.towns.map do |town|
        town.to_hash
      end
    end

    def search(town_id)
      town = DAO::TownDAO.instance.search(town_id)
      raise "El pueblo no existe: #{town_id}" unless town
      town.to_hash
  end

    def desactive(town_id)
      town = DAO::TownDAO.instance.search(town_id)
      raise "El usuario no existe: #{town_id}" unless town

      DAO::TownDAO.instance.inactive(town_id)
    end

    def active(town_id)
      town = DAO::TownDAO.instance.search_admin(town_id)
      raise "El usuario no existe: #{town_id}" unless town

      DAO::TownDAO.instance.active(town_id)
    end
  end
end
