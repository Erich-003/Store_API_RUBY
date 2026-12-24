# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    extension :pg_triggers

    create_table(:towns) do
      Serial      :town_id, primary_key: true
      String      :name, size: 50, null: false
      String      :code, size: 10, null: false
      Boolean     :active, default: true
      Integer     :state_id, null: false

      DateTime :created_at, default: Sequel.function(:NOW)
      DateTime :updated_at, default: Sequel.function(:NOW)
    end

    alter_table(:towns) do
      add_foreign_key [:state_id], :states, key: :state_id, on_delete: :restrict
    end

    alter_table(:ads) do
      add_foreign_key [:town_id], :towns, key: :town_id, on_delete: :restrict
    end

    pgt_updated_at(:towns,
                   :updated_at,
                   function_name: 'update_updated_at_column_at_towns_table',
                   trigger_name: :set_updated_at)
  end

  down do
    alter_table(:ads) do
      drop_foreign_key [:town_id]
    end
    drop_table(:towns)
  end
end
