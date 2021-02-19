# frozen_string_literal: true

require './api/models/state'

module DAO
  # DAO Class to manage tracks
  class StateDAO
    include Singleton

    def add(name)
        model.insert(  
          name: name
        )
    end

    def search(state_id)
      model.find(state_id: state_id, active: true)
    end

    def search_admin(state_id)
      model.find(state_id: state_id)
    end

    def inactive(state_id)
      model.where(state_id: state_id, active: true).update(active: false)
    end
    def active(state_id)
      model.where(state_id: state_id, active: false).update(active: true)
    end

    def show_all_states
      model.where(active: true).all
    end

    private

    def model
      Models::State
    end
  end
end
