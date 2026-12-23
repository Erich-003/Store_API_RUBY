# frozen_string_literal: true

# password_hash is created in 001 on a clean install. This migration remains
# for databases that still need the column, without requiring pgcrypto.
Sequel.migration do
  up do
    columns = schema(:users).map(&:first)
    unless columns.include?(:password_hash)
      alter_table(:users) do
        add_column :password_hash, String, null: true
      end
    end
  end

  down do
    # Do not drop password_hash: 001 owns the column on clean installs.
  end
end
