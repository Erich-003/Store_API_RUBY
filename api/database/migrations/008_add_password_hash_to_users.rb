# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    extension :pg_triggers

    alter_table(:users) do
      add_column :password_hash, String, null: true
      # We'll keep 'code' for backward compatibility during transition
      # but new users will use password_hash
    end

    # Update existing users: hash their current 'code' as password
    # This is a one-time migration for existing data
    run <<-SQL
      UPDATE users
      SET password_hash = crypt(code, gen_salt('bf', 12))
      WHERE password_hash IS NULL;
    SQL

    # Now make password_hash not null for future inserts
    alter_table(:users) do
      set_column_not_null :password_hash
    end

    pgt_updated_at(:users,
                   :updated_at,
                   function_name: 'update_updated_at_column_at_users_table',
                   trigger_name: :set_updated_at)
  end

  down do
    alter_table(:users) do
      drop_column :password_hash
    end
  end
end