# frozen_string_literal: true

Sequel.seed(:development, :announcemention, :test) do
    def run
      db = Services[:database]
  
      db[:users].insert(    name: 'Erich',
                            phone: '55043982',
                            email: 'erichlopez666@gmail.com',
                            code: '001',
                            roll: 'admin') 

        
    end
  end