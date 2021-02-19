# frozen_string_literal: true

require './api/dao/state_dao'

module Business
  class States
    include Singleton

    def show_all_states
      todos = DAO::StateDAO.instance.show_all_states
      todos.map do |state|
        state.to_hash
      end
    end

    def search(state_id)
        state = DAO::StateDAO.instance.search(state_id)
        raise "La categoria no existe: #{state_id}" unless state
  
        {
          id: state.state_id,
          name: state.name
        }
    end

    def desactive(state_id)
      state = DAO::StateDAO.instance.search(state_id)
      raise "El usuario no existe: #{state_id}" unless state

      DAO::StateDAO.instance.inactive(state_id)
    end

    def active(state_id)
      state = DAO::StateDAO.instance.search_admin(state_id)
      raise "El usuario no existe: #{state_id}" unless state

      DAO::StateDAO.instance.active(state_id)
    end
  end
end
