# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    extension :pg_triggers

    create_table(:categories) do
      Serial      :category_id, primary_key: true
      String      :name, size: 50, null: false
      Integer     :parent_id, null: false, default: 0
      Boolean     :active, default: true

      DateTime :created_at, default: Sequel.function(:NOW)
      DateTime :updated_at, default: Sequel.function(:NOW)
    end

    # Self-referential foreign key for category hierarchy
    alter_table(:categories) do
      add_foreign_key :parent_id, :categories, key: :category_id, on_delete: :restrict
    end

    pgt_updated_at(:categories,
                   :updated_at,
                   function_name: 'update_updated_at_column_at_categories_table',
                   trigger_name: :set_updated_at)
  end

  down do
    drop_table(:categories)
  end
end