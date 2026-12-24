# frozen_string_literal: true

require './api/dao/town_dao'
require './api/dao/state_dao'
require './api/utils/validators'

module Business
  class Towns
    def initialize(town_dao = DAO::TownDAO.new, state_dao = DAO::StateDAO.new)
      @town_dao = town_dao
      @state_dao = state_dao
    end

    def show_all_towns
      @town_dao.show_all_towns.map(&:to_hash)
    end

    def search_by_state(state_id)
      Utils::Validators.validate_id!(state_id)
      state = @state_dao.search(state_id)
      raise NotFoundError, "El estado no existe: #{state_id}" unless state

      @town_dao.search_by_state(state_id).map(&:to_hash)
    end

    def search(town_id)
      Utils::Validators.validate_id!(town_id)
      town = @town_dao.search(town_id)
      raise NotFoundError, "El municipio no existe: #{town_id}" unless town

      state = @state_dao.search(town.state_id)
      raise NotFoundError, "El municipio no existe: #{town_id}" unless state

      town.to_hash
    end

    def desactive(town_id)
      Utils::Validators.validate_id!(town_id)
      town = @town_dao.search(town_id)
      raise NotFoundError, "El municipio no existe: #{town_id}" unless town

      @town_dao.inactive(town_id)
    end

    def active(town_id)
      Utils::Validators.validate_id!(town_id)
      town = @town_dao.search_admin(town_id)
      raise NotFoundError, "El municipio no existe: #{town_id}" unless town

      @town_dao.active(town_id)
    end

    class NotFoundError < StandardError; end
  end
end
