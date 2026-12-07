# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    # Users: búsquedas por login y unicidad
    add_index :users, :phone, unique: true, name: 'idx_users_phone_unique'
    add_index :users, :email, unique: true, name: 'idx_users_email_unique'
    add_index :users, :active, name: 'idx_users_active'

    # Ads: filtros frecuentes en listados
    add_index :ads, :user_id, name: 'idx_ads_user_id'
    add_index :ads, :category_id, name: 'idx_ads_category_id'
    add_index :ads, :town_id, name: 'idx_ads_town_id'
    add_index :ads, :status, name: 'idx_ads_status'
    add_index :ads, :created_at, name: 'idx_ads_created_at'
    # Compuestos para queries típicas
    add_index :ads, [:category_id, :status, :created_at], name: 'idx_ads_cat_status_date'
    add_index :ads, [:town_id, :status, :created_at], name: 'idx_ads_town_status_date'
    add_index :ads, [:user_id, :status], name: 'idx_ads_user_status'

    # Pictures: lookup por ad
    add_index :pictures, :ad_id, name: 'idx_pictures_ad_id'

    # Categories: árbol de categorías
    add_index :categories, :parent_id, name: 'idx_categories_parent_id'
    add_index :categories, :active, name: 'idx_categories_active'

    # Towns: filtro por estado
    add_index :towns, :state_id, name: 'idx_towns_state_id'
    add_index :towns, :active, name: 'idx_towns_active'

    # States
    add_index :states, :active, name: 'idx_states_active'
  end

  down do
    # Índices se eliminan automático con drop_table, pero por claridad:
    drop_index :users, :phone, name: 'idx_users_phone_unique'
    drop_index :users, :email, name: 'idx_users_email_unique'
    drop_index :users, :active, name: 'idx_users_active'

    drop_index :ads, :user_id, name: 'idx_ads_user_id'
    drop_index :ads, :category_id, name: 'idx_ads_category_id'
    drop_index :ads, :town_id, name: 'idx_ads_town_id'
    drop_index :ads, :status, name: 'idx_ads_status'
    drop_index :ads, :created_at, name: 'idx_ads_created_at'
    drop_index :ads, [:category_id, :status, :created_at], name: 'idx_ads_cat_status_date'
    drop_index :ads, [:town_id, :status, :created_at], name: 'idx_ads_town_status_date'
    drop_index :ads, [:user_id, :status], name: 'idx_ads_user_status'

    drop_index :pictures, :ad_id, name: 'idx_pictures_ad_id'

    drop_index :categories, :parent_id, name: 'idx_categories_parent_id'
    drop_index :categories, :active, name: 'idx_categories_active'

    drop_index :towns, :state_id, name: 'idx_towns_state_id'
    drop_index :towns, :active, name: 'idx_towns_active'

    drop_index :states, :active, name: 'idx_states_active'
  end
end