# frozen_string_literal: true

require './api/models/ad'

module DAO
  # DAO Class to manage tracks
  class AdDAO
    include Singleton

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
      if text
        return model.where(Sequel.like(:name, "%#{text}") | Sequel.like(:description, "%#{text}")).where(options).order(Sequel.desc(:created_at)).all
      else
        return model.where(options).order(Sequel.desc(:created_at)).all
      end
    end

    def search(ad_id)
      model.find(ad_id: ad_id)
    end

    def update(ad_id, name, price, description, status, category_id, town_id)
      model.where(ad_id: ad_id).update(name: name, price: price, description: description, status: status, category_id: category_id, town_id: town_id)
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
