# frozen_string_literal: true

require './api/models/announcement'

module DAO
  # DAO Class to manage tracks
  class AnnouncementDAO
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

    def show_all_announcements(options, text)
      if text
        return model.where(Sequel.like(:name, "%#{text}") | Sequel.like(:description, "%#{text}")).where(options).order(Sequel.desc(:created_at)).all
      else
        return model.where(options).order(Sequel.desc(:created_at)).all
      end
    end

    def search(announcement_id)
      model.find(announcement_id: announcement_id)
    end

    def update(announcement_id, name, price, description, status, category_id, town_id)
      model.where(announcement_id: announcement_id).update(name: name, price: price, description: description, status: status, category_id: category_id, town_id: town_id)
    end

    def delete(announcement_id)
      model.where(announcement_id: announcement_id).delete
    end

    def delete_all_announcements(user_id)
      model.where(user_id: user_id).delete
    end

    private

    def model
      Models::Announcement
    end
  end
end
