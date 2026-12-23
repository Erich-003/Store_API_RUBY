# frozen_string_literal: true

Sequel.seed(:development, :test) do
    def run
      db = Services[:database]
      return if db[:states].count.positive?

  
      db[:states].insert(    name: 'PINAR DEL RIO',
                                code: '21',
                                active: true) 

      db[:states].insert(    name: 'ARTEMISA',
                                code: '22',
                                active: true)    

      db[:states].insert(    name: 'LA HABANA',
                                code: '23',
                                active: true)    

      db[:states].insert(    name: 'MAYABEQUE',
                                code: '24',
                                active: true)    

      db[:states].insert(    name: 'MATANZAS',
                                code: '25',
                                active: true)    

      db[:states].insert(    name: 'VILLA CLARA',
                                code: '26',
                                active: true)    

      db[:states].insert(    name: 'CIENFUEGOS',
                                code: '27',
                                active: true)    

      db[:states].insert(    name: 'SANCTI SPIRITUS',
                                code: '28',
                                active: true)    

      db[:states].insert(    name: 'CIEGO DE AVILA',
                                code: '29',
                                active: true)    

      db[:states].insert(    name: 'CAMAGUEY',
                                code: '30',
                                active: true)    

      db[:states].insert(    name: 'LAS TUNAS',
                                code: '31',
                                active: true)    

      db[:states].insert(    name: 'HOLGUIN',
                                code: '32',
                                active: true)    

      db[:states].insert(    name: 'GRANMA',
                                code: '33',
                                active: true)    

      db[:states].insert(    name: 'SANTIAGO DE CUBA',
                                code: '34',
                                active: true)    

      db[:states].insert(    name: 'GUANTANAMO',
                                code: '35',
                                active: true)    

      db[:states].insert(    name: 'ISLA DE LA JUVENTUD',
                                code: '4001',
                                active: true)    
    end
  end