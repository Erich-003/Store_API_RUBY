# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    extension :pg_triggers

    create_table(:ads) do
      Serial      :ad_id, primary_key: true
      String      :name, size: 100, null: false
      BigDecimal  :price, size: [10, 2], null: false
      String      :description, text: true, null: false
      String      :status, size: 20, null: false
      Integer     :user_id, null: false
      Integer     :category_id, null: false
      Integer     :town_id, null: false

      DateTime :created_at, default: Sequel.function(:NOW)
      DateTime :updated_at, default: Sequel.function(:NOW)
    end

    # categories (003) and towns (005) do not exist yet, so only the users FK
    # can be added here. The remaining FKs are added in those migrations.
    alter_table(:ads) do
      add_foreign_key [:user_id], :users, key: :user_id, on_delete: :cascade
    end

    pgt_updated_at(:ads,
                   :updated_at,
                   function_name: 'update_updated_at_column_at_ads_table',
                   trigger_name: :set_updated_at)
  end

  down do
    drop_table(:ads)
  end
end
