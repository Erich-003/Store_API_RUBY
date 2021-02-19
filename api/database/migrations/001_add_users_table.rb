# frozen_string_literal: true

Sequel.migration do
    transaction
  
    up do
      extension :pg_triggers
  
      create_table(:users) do
        Serial      :user_id, primary_key: true
        String      :name, size: 50, null: false
        String      :phone, unique: true, null: false
        String      :email, unique: true, null: false
        String      :code, null: false
        Boolean     :active, default: true
        String      :roll, default: 'user'
  
        DateTime :created_at, default: Sequel.function(:NOW)
        DateTime :updated_at, default: Sequel.function(:NOW)
      end
  
      pgt_updated_at(:users,
                     :updated_at,
                     function_name: 'update_updated_at_column_at_users_table',
                     trigger_name: :set_updated_at)
  
      # down do
      #   drop_table(:users)
      # end    
                 
    end
  end
  