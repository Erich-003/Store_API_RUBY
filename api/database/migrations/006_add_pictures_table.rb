# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    extension :pg_triggers

    create_table(:pictures) do
      Serial      :picture_id, primary_key: true
      String      :base64, text: true, null: false
      Integer     :ad_id, null: false

      DateTime :created_at, default: Sequel.function(:NOW)
      DateTime :updated_at, default: Sequel.function(:NOW)
    end

    alter_table(:pictures) do
      add_foreign_key [:ad_id], :ads, key: :ad_id, on_delete: :cascade
    end

    pgt_updated_at(:pictures,
                   :updated_at,
                   function_name: 'update_updated_at_column_at_pictures_table',
                   trigger_name: :set_updated_at)
  end

  down do
    drop_table(:pictures)
  end
end