# frozen_string_literal: true

require './api/models/picture'

module DAO
  # DAO Class to manage tracks
  class PictureDAO
    include Singleton

    def add(base64, announcement_id)
        model.insert(
          base64: base64,
          announcement_id: announcement_id
        )
    end

    def search_by_announcement(announcement_id)
      model.where(announcement_id: announcement_id).all
    end

    def search(picture_id)
        model.find(picture_id: picture_id)
    end

    def update(picture_id, base64)
        model.where(picture_id: picture_id).update(base64: base64)
    end

    def delete_all(announcement_id)
        model.where(announcement_id: announcement_id).delete
    end

    private

    def model
      Models::Picture
    end
  end
end
