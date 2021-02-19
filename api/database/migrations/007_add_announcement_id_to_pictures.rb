# frozen_string_literal: true

Sequel.migration do
    transaction
  
    up do
      extension :pg_triggers
  
      alter_table :pictures do
        add_foreign_key :announcement_id, :announcements
      end
    end
  end