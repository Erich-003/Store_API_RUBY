# frozen_string_literal: true

require './api/models/ad'

module DAO
  # DAO Class to manage ads
  class AdDAO
    def add(name, price, description, status, user_id, category_id, town_id)
      model.insert(
        name: name,
        price: price,
        description: description,
        status: status,
        user_id: user_id,
        category_id: category_id,
        town_id: town_id
      )
    end

    def show_all_ads(options, text, catalog_only: false)
      dataset = model.eager(:category, :town, :pictures, user: :ads)
      dataset = apply_catalog_visibility(dataset) if catalog_only

      if text && !text.to_s.empty?
        pattern = "%#{dataset.escape_like(text.to_s)}%"
        dataset = dataset.where(Sequel.ilike(:name, pattern) | Sequel.ilike(:description, pattern))
      end

      dataset = dataset.where { price >= options[:min_price] } if options[:min_price]
      dataset = dataset.where { price <= options[:max_price] } if options[:max_price]

      filtered_options = options.reject { |k, v| %i[text min_price max_price page per_page state_id].include?(k) || v.nil? }

      dataset = dataset.where(filtered_options) unless filtered_options.empty?
      if options[:state_id]
        province_towns = db[:towns].where(state_id: options[:state_id]).select(:town_id)
        dataset = dataset.where(Sequel[:ads][:town_id] => province_towns)
      end
      dataset = dataset.order(Sequel.desc(:created_at))

      if options[:page] || options[:per_page]
        page = [options[:page].to_i, 1].max
        per_page = options[:per_page].to_i
        per_page = 50 if per_page <= 0
        per_page = 100 if per_page > 100
        dataset = dataset.limit(per_page, (page - 1) * per_page)
      end

      dataset.all
    end

    def search(ad_id)
      model.find(ad_id: ad_id)
    end

    def search_with_relations(ad_id)
      model.eager(:category, :town, :pictures, :user).where(ad_id: ad_id).first
    end

    def search_by_name(name, user_id = nil, catalog_only: false)
      pattern = "%#{model.dataset.escape_like(name.to_s)}%"
      dataset = model.eager(:category, :town, :pictures, :user)
                     .where(Sequel.ilike(:name, pattern))
      dataset = dataset.where(user_id: user_id) if user_id
      dataset = apply_catalog_visibility(dataset) if catalog_only
      dataset.order(Sequel.desc(:created_at)).all
    end

    def catalog_visible?(ad)
      return false unless ad

      user = ad.user
      category = ad.category
      town = ad.town
      return false unless user&.active && category&.active && town&.active

      town.state&.active ? true : false
    end

    def update(ad_id, name, price, description, status, category_id, town_id)
      model.where(ad_id: ad_id).update(
        name: name,
        price: price,
        description: description,
        status: status,
        category_id: category_id,
        town_id: town_id
      )
    end

    def delete(ad_id)
      model.where(ad_id: ad_id).delete
    end

    def delete_all_ads(user_id)
      model.where(user_id: user_id).delete
    end

    def db
      model.db
    end

    private

    def apply_catalog_visibility(dataset)
      active_users = db[:users].where(active: true).select(:user_id)
      active_categories = db[:categories].where(active: true).select(:category_id)
      active_states = db[:states].where(active: true).select(:state_id)
      active_towns = db[:towns].where(active: true, state_id: active_states).select(:town_id)

      dataset
        .where(Sequel[:ads][:user_id] => active_users)
        .where(Sequel[:ads][:category_id] => active_categories)
        .where(Sequel[:ads][:town_id] => active_towns)
    end

    def model
      Models::Ad
    end
  end
end
