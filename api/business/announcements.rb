# frozen_string_literal: true

require './api/dao/announcement_dao'

module Business
  class Announcements
    include Singleton

    def add_announcement(params)
      name = params[:name]
      price = params[:price]
      description = params[:description]
      status = params[:status]
      user_id = params[:user_id]
      category_id = params[:category_id]
      town_id = params[:town_id]
      images = params[:images]
      new_announcement_id = DAO::AnnouncementDAO.instance.add(name, price, description, status, user_id, category_id, town_id)
      images.each do |image|
        DAO::PictureDAO.instance.add(image, new_announcement_id)
      end
    end

    def show_all_announcements
      todos = DAO::AnnouncementDAO.instance.show_all_announcements
      r = todos.map do |announcement|
        next unless announcement.user_id != nil
        {
          id: announcement.announcement_id,
          name: announcement.name,
          price: announcement.price.round(2).to_f,
          description: announcement.description,
          status: announcement.status,
          user_id: announcement.user_id,
          category_id: announcement.category_id,
          town_id: announcement.town_id,
        }
      end
      r.reject(&:nil?)
    end

    def search(announcement_id)
      announcement = DAO::AnnouncementDAO.instance.search(announcement_id)
      raise "El announcemento no existe: #{announcement_id}" unless announcement
      user = DAO::UserDAO.instance.search(announcement.user_id)
      images = DAO::PictureDAO.instance.search_by_announcement(announcement_id)
      pictures = images.map do |image|
        image.to_hash
      end
      {
        announcement: {
          id: announcement.announcement_id,
          name: announcement.name,
          price: announcement.price.round(2).to_f,
          description: announcement.description,
          status: announcement.status,
          user_id: announcement.user_id,
          category_id: announcement.category_id,
          town_id: announcement.town_id,
        },
        images: pictures,
        user: user.to_hash,
      }
    end

    def search_by_user(user_id)
      user = DAO::UserDAO.instance.search(user_id)
      raise "El usuario no existe: #{user_id}" unless user
      user.announcements.map do |announcement|
        {
          id: announcement.announcement_id,
          name: announcement.name,
          price: announcement.price.round(2).to_f,
          description: announcement.description,
          status: announcement.status,
          user_id: announcement.user_id,
          category_id: announcement.category_id,
          town_id: announcement.town_id,
        }
      end
    end

    def search_by_category(category_id)
      category = DAO::CategoryDAO.instance.search(category_id)
      raise "El usuario no existe: #{category_id}" unless category
      category.announcements.map do |announcement|
        {
          id: announcement.announcement_id,
          name: announcement.name,
          price: announcement.price.round(2).to_f,
          description: announcement.description,
          status: announcement.status,
          user_id: announcement.user_id,
          category_id: announcement.category_id,
          town_id: announcement.town_id,
        }
      end
    end

    def search_by_town(town_id)
      town = DAO::TownDAO.instance.search(town_id)
      raise "El usuario no existe: #{town_id}" unless town
      town.announcements.map do |announcement|
        {
          id: announcement.announcement_id,
          name: announcement.name,
          price: announcement.price.round(2).to_f,
          description: announcement.description,
          status: announcement.status,
          user_id: announcement.user_id,
          category_id: announcement.category_id,
          town_id: announcement.town_id,
        }
      end
    end

    def update(params)
      announcement_id = params[:announcement_id]
      images = params[:images]
      name = params[:name] 
      price = params[:price] 
      description = params[:description] 
      status = params[:status] 
      category_id = params[:category_id] 
      town_id = params[:town_id]
      
      announcement = DAO::AnnouncementDAO.instance.search(announcement_id)
      raise "El anuncio no existe: #{announcement_id}" unless announcement

      DAO::AnnouncementDAO.instance.update(announcement_id, name, price, description, status, category_id, town_id)
      DAO::PictureDAO.instance.delete_all(announcement_id)
      if images !=nil
        images.each do |image|
          DAO::PictureDAO.instance.add(image, announcement_id)
        end
      end
    end

    def delete(announcement_id)
      announcement = DAO::AnnouncementDAO.instance.search(announcement_id)
      raise "El announcemento no existe: #{announcement_id}" unless announcement
      DAO::PictureDAO.instance.delete_all(announcement_id)
      DAO::AnnouncementDAO.instance.delete(announcement_id)
    end
  end
end
