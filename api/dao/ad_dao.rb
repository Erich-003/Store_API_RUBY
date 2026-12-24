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

    def show_all_ads(options, text)
      dataset = model.eager(:category, :town, :pictures, user: :ads)

      if text && !text.to_s.empty?
        pattern = "%#{dataset.escape_like(text.to_s)}%"
        dataset = dataset.where(Sequel.ilike(:name, pattern) | Sequel.ilike(:description, pattern))
      end

      dataset = dataset.where { price >= options[:min_price] } if options[:min_price]
      dataset = dataset.where { price <= options[:max_price] } if options[:max_price]

      filtered_options = options.reject { |k, v| %i[text min_price max_price page per_page].include?(k) || v.nil? }

      dataset = dataset.where(filtered_options) unless filtered_options.empty?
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

    def search_by_name(name, user_id = nil)
      pattern = "%#{model.dataset.escape_like(name.to_s)}%"
      dataset = model.eager(:category, :town, :pictures, :user)
                     .where(Sequel.ilike(:name, pattern))
      dataset = dataset.where(user_id: user_id) if user_id
      dataset.order(Sequel.desc(:created_at)).all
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

    def model
      Models::Ad
    end
  end
end
