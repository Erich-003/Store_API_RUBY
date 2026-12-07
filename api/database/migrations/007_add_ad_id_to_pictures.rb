# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    extension :pg_triggers

    # This migration is kept for historical compatibility
    # The foreign key was already added in 006_add_pictures_table.rb
    # This up does nothing if column already exists
    begin
      alter_table :pictures do
        add_foreign_key :ad_id, :ads, key: :ad_id, on_delete: :cascade
      end
    rescue Sequel::DatabaseError => e
      raise unless e.message.include?('already exists') || e.message.include?('duplicate')
    end
  end

  down do
    # Remove foreign key and column if it was added by this migration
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