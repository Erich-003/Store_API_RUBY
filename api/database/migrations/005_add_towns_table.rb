# frozen_string_literal: true

Sequel.migration do
    transaction
  
    up do
      extension :pg_triggers
  
      create_table(:towns) do
        Serial      :town_id, primary_key: true
        String      :name, size: 50, null: false
        String      :code, null: false
        Boolean     :active,  default: true
        Integer     :state_id, foreign_key: true, null: false
  
        DateTime :created_at, default: Sequel.function(:NOW)
        DateTime :updated_at, default: Sequel.function(:NOW)
      end
  
      pgt_updated_at(:towns,
                     :updated_at,
                     function_name: 'update_updated_at_column_at_towns_table',
                     trigger_name: :set_updated_at)
  
      # down do
      #   drop_table(:towns)
      # end
    end
  end
  