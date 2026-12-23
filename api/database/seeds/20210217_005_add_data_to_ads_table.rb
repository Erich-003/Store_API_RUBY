# frozen_string_literal: true

Sequel.seed(:development, :test) do
    def run
      db = Services[:database]
      return if db[:ads].count.positive?
      return if db[:users].where(user_id: 1).count.zero?
      return if db[:categories].where(category_id: 1).count.zero?
      return if db[:towns].where(town_id: 1).count.zero?

  
      db[:ads].insert(    name: 'laptop',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 1,
                            town_id: 1) 
      db[:ads].insert(    name: 'telefono',
                            price: '25',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 2,
                            town_id: 2) 
      db[:ads].insert(    name: 'movil',
                            price: '30',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 3,
                            town_id: 3) 
      db[:ads].insert(    name: 'laptop',
                            price: '50',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 4,
                            town_id: 4) 
      db[:ads].insert(    name: 'telefono',
                            price: '40',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 5,
                            town_id: 5) 
      db[:ads].insert(    name: 'movil',
                            price: '28',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 6,
                            town_id: 6) 
      db[:ads].insert(    name: 'laptop',
                            price: '22',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 7,
                            town_id: 7) 
      db[:ads].insert(    name: 'telefono',
                            price: '24',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 1,
                            town_id: 8) 
      db[:ads].insert(    name: 'movil',
                            price: '42',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 2,
                            town_id: 9) 
      db[:ads].insert(    name: 'laptop',
                            price: '55',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 3,
                            town_id: 10) 
      db[:ads].insert(    name: 'telefono',
                            price: '45',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 4,
                            town_id: 11) 
      db[:ads].insert(    name: 'movil',
                            price: '15',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: 1,
                            category_id: 5,
                            town_id: 12)   
    end
  end