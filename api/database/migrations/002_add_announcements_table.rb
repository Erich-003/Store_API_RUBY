# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    extension :pg_triggers

    create_table(:announcements) do
      Serial      :announcement_id, primary_key: true
      String      :name, size: 50, null: false
      BigDecimal  :price, null: false
      String      :description, null: false
      String      :status, null: false
      Integer     :user_id, foreign_key: true, null: false
      Integer     :category_id, foreign_key: true, null: false
      Integer     :town_id, foreign_key: true, null: false

      DateTime :created_at, default: Sequel.function(:NOW)
      DateTime :updated_at, default: Sequel.function(:NOW)
    end

    pgt_updated_at(:announcements,
                   :updated_at,
                   function_name: 'update_updated_at_column_at_announcements_table',
                   trigger_name: :set_updated_at)

    # down do
    #   drop_table(:announcements)
    # end
  end
end
