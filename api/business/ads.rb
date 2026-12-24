# frozen_string_literal: true

require './api/dao/ad_dao'
require './api/dao/picture_dao'
require './api/dao/category_dao'
require './api/dao/town_dao'
require './api/utils/validators'
require './api/utils/image_validator'

module Business
  class Ads
    def initialize(ad_dao = DAO::AdDAO.new, picture_dao = DAO::PictureDAO.new,
                   category_dao = DAO::CategoryDAO.new, town_dao = DAO::TownDAO.new)
      @ad_dao = ad_dao
      @picture_dao = picture_dao
      @category_dao = category_dao
      @town_dao = town_dao
    end

    def add(name, price, description, status, user_id, category_id, town_id, images = [])
      Utils::Validators.validate!(Utils::Validators::AdCreate, {
        name: name,
        price: price,
        description: description,
        status: status,
        user_id: user_id,
        category_id: category_id,
        town_id: town_id,
        images: images
      })
      validate_images!(images)
      ensure_category!(category_id)
      ensure_town!(town_id)

      db.transaction do
        ad_id = @ad_dao.add(name, price, description, status, user_id, category_id, town_id)
        Array(images).each do |image|
          @picture_dao.add(image, ad_id)
        end
        ad_id
      end
    end

    def show(filters = {}, catalog_only: true)
      validated_filters = Utils::Validators.validate!(Utils::Validators::AdFilters, filters)

      ads = @ad_dao.show_all_ads(validated_filters, validated_filters[:text], catalog_only: catalog_only)

      ads.map do |ad|
        next unless ad.user_id
        fill_ad(ad).merge(miniature: miniature(ad))
      end.compact
    end

    def search(ad_id, catalog_only: false, viewer_id: nil, viewer_admin: false)
      Utils::Validators.validate!(Utils::Validators::IdParam, { id: ad_id })

      ad = @ad_dao.search_with_relations(ad_id)
      raise NotFoundError, "El anuncio no existe: #{ad_id}" unless ad
      if catalog_only && !visible_to_viewer?(ad, viewer_id, viewer_admin)
        raise NotFoundError, "El anuncio no existe: #{ad_id}"
      end

      pictures = ad.pictures.map { |p| { picture_id: p.picture_id, base64: p.base64 } }

      # Public contact already shown with the ad. Account secrets stay out.
      user = {
        id: ad.user_id,
        name: ad.user.name,
        phone: ad.user.phone,
        email: ad.user.email
      }

      fill_ad(ad).merge(contact: user, pictures: pictures, miniature: miniature(ad))
    end

    def search_by_name(name, owner_id = nil, catalog_only: true)
      Utils::Validators.validate!(Utils::Validators::AdFilters, { text: name })

      ads = @ad_dao.search_by_name(name, owner_id, catalog_only: catalog_only)
      raise NotFoundError, "No se encontraron anuncios con ese nombre" if ads.empty?

      ads.map { |ad| fill_ad(ad).merge(miniature: miniature(ad)) }
    end

    def catalog_visible_ad?(ad)
      @ad_dao.catalog_visible?(ad)
    end

    def visible_to_viewer?(ad, viewer_id, viewer_admin)
      return true if viewer_admin
      return true if viewer_id && ad.user_id.to_i == viewer_id.to_i

      catalog_visible_ad?(ad)
    end

    def update(ad_id, name, price, description, status, category_id, town_id, images = nil)
      payload = {
        ad_id: ad_id,
        name: name,
        price: price,
        description: description,
        status: status,
        category_id: category_id,
        town_id: town_id
      }
      payload[:images] = images unless images.nil?

      Utils::Validators.validate!(Utils::Validators::AdUpdate, payload)
      validate_images!(images) unless images.nil?
      ensure_category!(category_id)
      ensure_town!(town_id)

      ad = @ad_dao.search(ad_id)
      raise NotFoundError, "El anuncio no existe: #{ad_id}" unless ad

      db.transaction do
        @ad_dao.update(ad_id, name, price, description, status, category_id, town_id)
        unless images.nil?
          @picture_dao.delete_all(ad_id)
          images.each do |image|
            @picture_dao.add(image, ad_id)
          end
        end
      end

      { success: true }
    end

    def delete(ad_id)
      Utils::Validators.validate!(Utils::Validators::IdParam, { id: ad_id })

      ad = @ad_dao.search(ad_id)
      raise NotFoundError, "El anuncio no existe: #{ad_id}" unless ad

      db.transaction do
        @picture_dao.delete_all(ad_id)
        @ad_dao.delete(ad_id)
      end
      { success: true }
    end

    private

    def fill_ad(ad)
      {
        id: ad.ad_id,
        name: ad.name,
        price: ad.price.to_f.round(2),
        description: ad.description,
        status: ad.status,
        category_name: ad.category&.name,
        town_name: ad.town&.name,
      }
    end

    def miniature(ad)
      ad.pictures.first&.base64 || 'default'
    end

    def db
      @ad_dao.db
    end

    def validate_images!(images)
      Utils::ImageValidator.validate_list!(images)
    rescue Utils::ImageValidator::InvalidImage => e
      raise ValidationError, e.message
    end

    def ensure_category!(category_id)
      category = @category_dao.search(category_id)
      raise NotFoundError, "La categoria no existe: #{category_id}" unless category
    end

    def ensure_town!(town_id)
      town = @town_dao.search(town_id)
      raise NotFoundError, "El municipio no existe: #{town_id}" unless town
    end

    class NotFoundError < StandardError; end
    class ValidationError < StandardError; end
  end
end
