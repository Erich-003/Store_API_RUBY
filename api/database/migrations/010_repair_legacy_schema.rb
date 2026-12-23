# frozen_string_literal: true

require 'bcrypt'

# Repairs databases that applied the original 001-009 migrations:
# leftover users.code, parent_id = 0 roots, and missing ads foreign keys.
Sequel.migration do
  up do
    user_columns = schema(:users).map(&:first)

    unless user_columns.include?(:password_hash)
      alter_table(:users) do
        add_column :password_hash, String
      end
    end

    if user_columns.include?(:code)
      from(:users).where(password_hash: nil).each do |row|
        next if row[:code].to_s.empty?

        from(:users).where(user_id: row[:user_id]).update(
          password_hash: BCrypt::Password.create(row[:code], cost: 12)
        )
      end

      alter_table(:users) do
        drop_column :code
      end
    end

    if from(:users).where(password_hash: nil).count.zero?
      alter_table(:users) do
        set_column_not_null :password_hash
      end
    end

    category_columns = schema(:categories).map(&:first)
    if category_columns.include?(:parent_id)
      fk_names = foreign_key_list(:categories).map { |fk| fk[:name] }
      fk_names.each do |name|
        alter_table(:categories) { drop_constraint(name) }
      end

      alter_table(:categories) do
        set_column_allow_null :parent_id
      end

      from(:categories).where(parent_id: 0).update(parent_id: nil)

      alter_table(:categories) do
        add_foreign_key [:parent_id], :categories, key: :category_id, on_delete: :restrict
      end
    end

    ads_fks = foreign_key_list(:ads).map { |fk| fk[:columns] }
    unless ads_fks.include?([:category_id])
      alter_table(:ads) do
        add_foreign_key [:category_id], :categories, key: :category_id, on_delete: :restrict
      end
    end
    unless ads_fks.include?([:town_id])
      alter_table(:ads) do
        add_foreign_key [:town_id], :towns, key: :town_id, on_delete: :restrict
      end
    end
  end

  down do
    # Irreversible data repair.
  end
end
