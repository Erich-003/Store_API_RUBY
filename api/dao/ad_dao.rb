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

      # Build search conditions individually, excluding parameters that
      # don't represent columns in the ads table
      if text
        dataset = dataset.where(Sequel.like(:name, "%#{text}%") | Sequel.like(:description, "%#{text}%"))
      end

      # Apply individual filter conditions only for actual column names
      # Filter out :text, :min_price, :max_price from options as they are
      # not columns - they are handled separately above
      filtered_options = options.reject { |k, _| %i[text min_price max_price].include?(k) }

      dataset.where(filtered_options).order(Sequel.desc(:created_at)).all
    end

    def search(ad_id)
      model.find(ad_id: ad_id)
    end

    def search_with_relations(ad_id)
      model.eager(:category, :town, :pictures, :user).find(ad_id: ad_id)
    end

    def search_by_name(name)
      model.eager(:category, :town, :pictures, :user)
           .where(Sequel.like(:name, "%#{name}%"))
           .order(Sequel.desc(:created_at))
           .all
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

    private

    def model
      Models::Ad
    end
  end
end