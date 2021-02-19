# frozen_string_literal: true

Sequel.seed(:development, :announcemention, :test) do
    def run
      db = Services[:database]
  
      db[:announcements].insert(    name: 'laptop',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 1,
                            town_id: 1) 
      db[:announcements].insert(    name: 'telefono',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 2,
                            town_id: 2) 
      db[:announcements].insert(    name: 'movil',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 3,
                            town_id: 3) 
      db[:announcements].insert(    name: 'laptop',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 4,
                            town_id: 4) 
      db[:announcements].insert(    name: 'telefono',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 5,
                            town_id: 5) 
      db[:announcements].insert(    name: 'movil',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 6,
                            town_id: 6) 
      db[:announcements].insert(    name: 'laptop',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 7,
                            town_id: 7) 
      db[:announcements].insert(    name: 'telefono',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 1,
                            town_id: 8) 
      db[:announcements].insert(    name: 'movil',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 2,
                            town_id: 9) 
      db[:announcements].insert(    name: 'laptop',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 3,
                            town_id: 10) 
      db[:announcements].insert(    name: 'telefono',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 4,
                            town_id: 11) 
      db[:announcements].insert(    name: 'movil',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 5,
                            town_id: 12)   
    end
  end