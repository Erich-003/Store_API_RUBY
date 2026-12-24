# frozen_string_literal: true

require './api/dao/state_dao'
require './api/utils/validators'

module Business
  class States
    def initialize(state_dao = DAO::StateDAO.new)
      @state_dao = state_dao
    end

    def show_all_states
      @state_dao.show_all_states.map(&:to_hash)
    end

    def search(state_id)
      Utils::Validators.validate_id!(state_id)
      state = @state_dao.search(state_id)
      raise NotFoundError, "El estado no existe: #{state_id}" unless state

      {
        id: state.state_id,
        name: state.name
      }
    end

    def desactive(state_id)
      Utils::Validators.validate_id!(state_id)
      state = @state_dao.search(state_id)
      raise NotFoundError, "El estado no existe: #{state_id}" unless state

      @state_dao.inactive(state_id)
    end

    def active(state_id)
      Utils::Validators.validate_id!(state_id)
      state = @state_dao.search_admin(state_id)
      raise NotFoundError, "El estado no existe: #{state_id}" unless state

      @state_dao.active(state_id)
    end

    class NotFoundError < StandardError; end
  end
end
