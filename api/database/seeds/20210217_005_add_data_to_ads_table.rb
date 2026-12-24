# frozen_string_literal: true

Sequel.seed(:development, :test) do
    def run
      db = Services[:database]
      return if db[:ads].count.positive?

      user_id = db[:users].where(phone: '555000111').get(:user_id) || db[:users].order(:user_id).get(:user_id)
      category_ids = db[:categories].order(:category_id).limit(7).select_map(:category_id)
      town_ids = db[:towns].order(:town_id).limit(12).select_map(:town_id)
      return if user_id.nil? || category_ids.size < 7 || town_ids.size < 12

      category_id = ->(index) { category_ids[index - 1] }
      town_id = ->(index) { town_ids[index - 1] }

  
      db[:ads].insert(    name: 'laptop',
                            price: '20',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(1),
                            town_id: town_id.call(1)) 
      db[:ads].insert(    name: 'telefono',
                            price: '25',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(2),
                            town_id: town_id.call(2)) 
      db[:ads].insert(    name: 'movil',
                            price: '30',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(3),
                            town_id: town_id.call(3)) 
      db[:ads].insert(    name: 'laptop',
                            price: '50',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(4),
                            town_id: town_id.call(4)) 
      db[:ads].insert(    name: 'telefono',
                            price: '40',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(5),
                            town_id: town_id.call(5)) 
      db[:ads].insert(    name: 'movil',
                            price: '28',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(6),
                            town_id: town_id.call(6)) 
      db[:ads].insert(    name: 'laptop',
                            price: '22',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(7),
                            town_id: town_id.call(7)) 
      db[:ads].insert(    name: 'telefono',
                            price: '24',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(1),
                            town_id: town_id.call(8)) 
      db[:ads].insert(    name: 'movil',
                            price: '42',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(2),
                            town_id: town_id.call(9)) 
      db[:ads].insert(    name: 'laptop',
                            price: '55',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(3),
                            town_id: town_id.call(10)) 
      db[:ads].insert(    name: 'telefono',
                            price: '45',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(4),
                            town_id: town_id.call(11)) 
      db[:ads].insert(    name: 'movil',
                            price: '15',
                            description: 'asdasdasdasdasdasd',
                            status: 'Se vende',
                            user_id: user_id,
                            category_id: category_id.call(5),
                            town_id: town_id.call(12))   
    end
  end