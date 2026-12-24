# frozen_string_literal: true

require './api/dao/picture_dao'
require './api/dao/ad_dao'
require './api/utils/validators'
require './api/utils/image_validator'

module Business
  class Pictures
    def initialize(picture_dao = DAO::PictureDAO.new, ad_dao = DAO::AdDAO.new)
      @picture_dao = picture_dao
      @ad_dao = ad_dao
    end

    def add_picture(params)
      Utils::Validators.validate!(Utils::Validators::PictureCreate, {
        base64: params[:base64],
        ad_id: params[:ad_id]
      })
      validate_image!(params[:base64])

      ad = @ad_dao.search(params[:ad_id])
      raise NotFoundError, "El anuncio no existe: #{params[:ad_id]}" unless ad

      existing = @picture_dao.search_by_ad(params[:ad_id])
      if existing.size >= Utils::ImageValidator::MAX_IMAGES_PER_AD
        raise ValidationError, "Se permiten como máximo #{Utils::ImageValidator::MAX_IMAGES_PER_AD} imágenes"
      end

      @picture_dao.add(params[:base64], params[:ad_id])
    end

    def search_by_ad(ad_id, viewer_id: nil, viewer_admin: false)
      Utils::Validators.validate_id!(ad_id)
      ad = readable_ad!(ad_id, viewer_id, viewer_admin)

      @picture_dao.search_by_ad(ad.ad_id).map(&:to_hash)
    end

    def search(picture_id, viewer_id: nil, viewer_admin: false)
      Utils::Validators.validate_id!(picture_id)
      picture = @picture_dao.search(picture_id)
      raise NotFoundError, "La imagen no existe: #{picture_id}" unless picture

      readable_ad!(picture.ad_id, viewer_id, viewer_admin)
      picture.to_hash
    end

    def update(params)
      Utils::Validators.validate!(Utils::Validators::PictureUpdate, {
        picture_id: params[:picture_id],
        base64: params[:base64]
      })
      validate_image!(params[:base64])

      picture = @picture_dao.search(params[:picture_id])
      raise NotFoundError, "La imagen no existe: #{params[:picture_id]}" unless picture

      @picture_dao.update(params[:picture_id], params[:base64])
    end

    def ad_for_picture(picture_id)
      Utils::Validators.validate_id!(picture_id)
      picture = @picture_dao.search(picture_id)
      raise NotFoundError, "La imagen no existe: #{picture_id}" unless picture

      ad = @ad_dao.search(picture.ad_id)
      raise NotFoundError, "El anuncio no existe: #{picture.ad_id}" unless ad

      ad
    end

    def ad_by_id(ad_id)
      Utils::Validators.validate_id!(ad_id)
      ad = @ad_dao.search(ad_id)
      raise NotFoundError, "El anuncio no existe: #{ad_id}" unless ad

      ad
    end

    def readable_ad!(ad_id, viewer_id, viewer_admin)
      ad = @ad_dao.search_with_relations(ad_id)
      raise NotFoundError, "El anuncio no existe: #{ad_id}" unless ad
      return ad if viewer_admin
      return ad if viewer_id && ad.user_id.to_i == viewer_id.to_i
      return ad if @ad_dao.catalog_visible?(ad)

      raise NotFoundError, "El anuncio no existe: #{ad_id}"
    end

    private

    def validate_image!(payload)
      Utils::ImageValidator.validate!(payload)
    rescue Utils::ImageValidator::InvalidImage => e
      raise ValidationError, e.message
    end

    class NotFoundError < StandardError; end
    class ValidationError < StandardError; end
  end
end
