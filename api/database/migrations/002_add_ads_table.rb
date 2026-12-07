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

    # Foreign keys (Sequel doesn't add them with foreign_key: true in create_table)
    alter_table(:ads) do
      add_foreign_key :user_id, :users, key: :user_id, on_delete: :cascade
      add_foreign_key :category_id, :categories, key: :category_id, on_delete: :restrict
      add_foreign_key :town_id, :towns, key: :town_id, on_delete: :restrict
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