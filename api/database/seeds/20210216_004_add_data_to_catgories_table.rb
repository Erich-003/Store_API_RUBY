# frozen_string_literal: true

Sequel.seed(:development, :announcemention, :test) do
    def run
      db = Services[:database]
  
      db[:categories].insert(   name: 'Computadoras',
                                parent_id: 0,
                                active: true) 

      db[:categories].insert(   name: 'Teléfonos',
                                parent_id: 0,
                                active: true) 

      db[:categories].insert(   name: 'Electrodomésticos',
                                parent_id: 0,
                                active: true) 

      db[:categories].insert(   name: 'Arte y artesanías',
                                parent_id: 0,
                                active: true) 

      db[:categories].insert(   name: 'Belleza y cuidado personal',
                                parent_id: 0,
                                active: true) 

      db[:categories].insert(   name: 'Libros',
                                parent_id: 0,
                                active: true) 

      db[:categories].insert(   name: 'Servicios',
                                parent_id: 0,
                                active: true) 
    end
  end