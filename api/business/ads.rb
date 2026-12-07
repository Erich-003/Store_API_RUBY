# frozen_string_literal: true

require './api/dao/ad_dao'
require './api/dao/picture_dao'
require './api/utils/validators'

module Business
  class Ads
    def initialize(ad_dao = DAO::AdDAO.new, picture_dao = DAO::PictureDAO.new)
      @ad_dao = ad_dao
      @picture_dao = picture_dao
    end

    def add(name, price, description, status, user_id, category_id, town_id, images = [])
      # Validate input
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

      # Use transaction to ensure atomicity
      DB.transaction do
        ad_id = @ad_dao.add(name, price, description, status, user_id, category_id, town_id)
        images.each do |image|
          @picture_dao.add(image, ad_id)
        end
        ad_id
      end
    end

    def show(filters = {})
      # Validate filters
      validated_filters = Utils::Validators.validate!(Utils::Validators::AdFilters, filters)

      # Use eager loading to avoid N+1 queries
      ads = @ad_dao.show_all_ads(validated_filters, validated_filters[:text])

      ads.map do |ad|
        next unless ad.user_id
        fill_ad(ad)
      end.compact
    end

    def search(ad_id)
      Utils::Validators.validate!(Utils::Validators::IdParam, { id: ad_id })

      ad = @ad_dao.search_with_relations(ad_id)
      raise NotFoundError, "El anuncio no existe: #{ad_id}" unless ad

      pictures = ad.pictures.map { |p| { base64: p.base64 } }

      user = {
        id: ad.user_id,
        name: ad.user.name,
        phone: ad.user.phone,
        email: ad.user.email
      }

      fill_ad(ad).merge(contact: user, pictures: pictures, miniature: miniature(ad))
    end

    def search_by_name(name)
      Utils::Validators.validate!(Utils::Validators::AdFilters, { text: name })

      ads = @ad_dao.search_by_name(name)
      raise NotFoundError, "No se encontraron anuncios con ese nombre" if ads.empty?

      ads.map { |ad| fill_ad(ad).merge(miniature: miniature(ad)) }
    end

    def update(ad_id, name, price, description, status, category_id, town_id, images = [])
      Utils::Validators.validate!(Utils::Validators::AdUpdate, {
        ad_id: ad_id,
        name: name,
        price: price,
        description: description,
        status: status,
        category_id: category_id,
        town_id: town_id,
        images: images
      })

      ad = @ad_dao.search(ad_id)
      raise NotFoundError, "El anuncio no existe: #{ad_id}" unless ad

      DB.transaction do
        @ad_dao.update(ad_id, name, price, description, status, category_id, town_id)
        @picture_dao.delete_all(ad_id)
        images.each do |image|
          @picture_dao.add(image, ad_id)
        end
      end

      { success: true }
    end

    def delete(ad_id)
      Utils::Validators.validate!(Utils::Validators::IdParam, { id: ad_id })

      ad = @ad_dao.search(ad_id)
      raise NotFoundError, "El anuncio no existe: #{ad_id}" unless ad

      @picture_dao.delete_all(ad_id)
      @ad_dao.delete(ad_id)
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

    # Access Sequel database for transactions
    def DB
      @ad_dao.model.db
    end

    class NotFoundError < StandardError; end
  end
end