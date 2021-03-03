# frozen_string_literal: true

require './api/dao/picture_dao'
require './api/models/ad'

module Business
  class Pictures
    include Singleton

    def add_picture(params)
      base64 = [:base64] 
      ad_id = [:ad_id]
      ad = DAO::AdDAO.instance.search(ad_id)
      raise "El ado no existe: #{ad_id}" unless ad
      DAO::PictureDAO.instance.add(base64, ad_id)
    end

    def search_by_ad(ad_id)
      ad = DAO::AdDAO.instance.search(ad_id)
      raise "El ado no existe: #{ad_id}" unless ad
      pictures = DAO::PictureDAO.instance.search_by_ad(ad_id)
      pictures.map do |picture|
        picture.to_hash
      end
    end

    def search(picture_id)
        picture = DAO::PictureDAO.instance.search(picture_id)
        raise "La imagen no existe: #{picture_id}" unless picture
        picture.to_hash
    end

    def update(params)
      picture_id = params[:picture_id] 
      base64 = params[:base64]
      picture = DAO::PictureDAO.instance.search(picture_id)
      raise "El usuario no existe: #{picture_id}" unless picture

      DAO::PictureDAO.instance.update(picture_id, base64)
    end
  end
end
