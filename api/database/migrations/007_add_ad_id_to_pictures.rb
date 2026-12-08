# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    extension :pg_triggers

    # This migration adds the foreign key and column for ad relationship
    # If column already exists (from migration 006), this up does nothing
    begin
      alter_table :pictures do
        add_column :ad_id, Integer
        add_foreign_key :ad_id, :ads, key: :ad_id, on_delete: :cascade
      end
    rescue Sequel::DatabaseError => e
      raise unless e.message.include?('already exists') || e.message.include?('duplicate')
    end
  end

  down do
    # Revert only changes made by this migration (007)
    # Remove foreign key first, then drop the column
    begin
      alter_table :pictures do
        drop_foreign_key :ad_id, :ads
        drop_column :ad_id
      end
    rescue Sequel::DatabaseError => e
      raise unless e.message.include?('does not exist')
    end
  end
end