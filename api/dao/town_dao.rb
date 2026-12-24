# frozen_string_literal: true

require './api/models/town'

module DAO
  # DAO Class to manage towns
  class TownDAO
    def add(name, state_id, code = nil)
      model.insert(
        name: name,
        state_id: state_id,
        code: code
      )
    end

    def show_all_towns
      model.where(active: true).all
    end

    def search(town_id)
      model.find(town_id: town_id, active: true)
    end

    def search_by_state(state_id)
      model.where(state_id: state_id, active: true).all
    end

    def search_admin(town_id)
      model.find(town_id: town_id)
    end

    def inactive(town_id)
      model.where(town_id: town_id, active: true).update(active: false)
    end

    def active(town_id)
      model.where(town_id: town_id, active: false).update(active: true)
    end

    private

    def model
      Models::Town
    end
  end
end