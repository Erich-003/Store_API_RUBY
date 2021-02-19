# frozen_string_literal: true

require './api/models/town'

module DAO
  # DAO Class to manage tracks
  class TownDAO
    include Singleton

    def add(name)
        model.insert(
          name: name
        )
    end

    def show_all_towns
      model.all
    end

    def search(town_id)
        model.find(town_id: town_id, active: true)
      end

    def search_by_state(state_id)
        model.find(state_id: state_id, active: true)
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
