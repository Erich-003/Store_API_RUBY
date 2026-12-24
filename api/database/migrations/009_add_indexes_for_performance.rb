# frozen_string_literal: true

Sequel.migration do
  transaction

  up do
    add_index :users, :active, name: 'idx_users_active', if_not_exists: true

    add_index :ads, :user_id, name: 'idx_ads_user_id', if_not_exists: true
    add_index :ads, :category_id, name: 'idx_ads_category_id', if_not_exists: true
    add_index :ads, :town_id, name: 'idx_ads_town_id', if_not_exists: true
    add_index :ads, :status, name: 'idx_ads_status', if_not_exists: true
    add_index :ads, :created_at, name: 'idx_ads_created_at', if_not_exists: true
    add_index :ads, [:category_id, :status, :created_at], name: 'idx_ads_cat_status_date', if_not_exists: true
    add_index :ads, [:town_id, :status, :created_at], name: 'idx_ads_town_status_date', if_not_exists: true
    add_index :ads, [:user_id, :status], name: 'idx_ads_user_status', if_not_exists: true

    add_index :pictures, :ad_id, name: 'idx_pictures_ad_id', if_not_exists: true

    add_index :categories, :parent_id, name: 'idx_categories_parent_id', if_not_exists: true
    add_index :categories, :active, name: 'idx_categories_active', if_not_exists: true

    add_index :towns, :state_id, name: 'idx_towns_state_id', if_not_exists: true
    add_index :towns, :active, name: 'idx_towns_active', if_not_exists: true

    add_index :states, :active, name: 'idx_states_active', if_not_exists: true
  end

  down do
    drop_index :users, :active, name: 'idx_users_active', if_exists: true

    drop_index :ads, :user_id, name: 'idx_ads_user_id', if_exists: true
    drop_index :ads, :category_id, name: 'idx_ads_category_id', if_exists: true
    drop_index :ads, :town_id, name: 'idx_ads_town_id', if_exists: true
    drop_index :ads, :status, name: 'idx_ads_status', if_exists: true
    drop_index :ads, :created_at, name: 'idx_ads_created_at', if_exists: true
    drop_index :ads, [:category_id, :status, :created_at], name: 'idx_ads_cat_status_date', if_exists: true
    drop_index :ads, [:town_id, :status, :created_at], name: 'idx_ads_town_status_date', if_exists: true
    drop_index :ads, [:user_id, :status], name: 'idx_ads_user_status', if_exists: true

    drop_index :pictures, :ad_id, name: 'idx_pictures_ad_id', if_exists: true

    drop_index :categories, :parent_id, name: 'idx_categories_parent_id', if_exists: true
    drop_index :categories, :active, name: 'idx_categories_active', if_exists: true

    drop_index :towns, :state_id, name: 'idx_towns_state_id', if_exists: true
    drop_index :towns, :active, name: 'idx_towns_active', if_exists: true

    drop_index :states, :active, name: 'idx_states_active', if_exists: true
  end
end
