# frozen_string_literal: true

require './api/tasks/seeder'

Sequel.seed(:development, :test) do
    def run
      db = Services[:database]
      return if db[:towns].count.positive?

      # The provinces seed file may already be marked applied from an earlier
      # run that skipped inserts. Restore any missing province codes first.
      Seeder.ensure_provinces!

      # Town rows use the historical province position (1 = code 21, ...).
      # Resolve that position to the state_id actually stored in this database.
      province_codes = {
        1 => '21', 2 => '22', 3 => '23', 4 => '24', 5 => '25',
        6 => '26', 7 => '27', 8 => '28', 9 => '29', 10 => '30',
        11 => '31', 12 => '32', 13 => '33', 14 => '34', 15 => '35'
      }
      province_ids = province_codes.transform_values do |code|
        db[:states].where(code: code).get(:state_id)
      end
      missing = province_ids.select { |_index, state_id| state_id.nil? }.keys
      raise "No se encontraron las provincias #{missing.join(', ')} para sembrar municipios" unless missing.empty?

  
      db[:towns].insert(    name: 'SANDINO',
                                code: '2101',
                                active: true,
                                state_id: province_ids[1]) 

      db[:towns].insert(    name: 'MANTUA',
                                code: '2102',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'MINAS DE MATAHAMBRE',
                                code: '2103',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'VINALES ',
                                code: '2104',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'LA PALMA',
                                code: '2105',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'LOS PALACIOS',
                                code: '2106',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'CONSOLACION DEL SUR',
                                code: '2107',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'PINAR DEL RIO',
                                code: '2108',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'SAN LUIS',
                                code: '2109',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'SAN JUAN Y MARTINEZ',
                                code: '2110',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'GUANE ',
                                code: '2111',
                                active: true,
                                state_id: province_ids[1])    

      db[:towns].insert(    name: 'BAHIA HONDA',
                                code: '2201',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'MARIEL',
                                code: '2202',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'GUANAJAY',
                                code: '2203',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'CAIMITO',
                                code: '2204',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'BAUTA',
                                code: '2205',
                                active: true,
                                state_id: province_ids[2])  

      db[:towns].insert(    name: 'SAN ANTONIO DE LOS BANOS',
                                code: '2206',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'GUIRA DE MELENA',
                                code: '2207',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'ALQUIZAR',
                                code: '2208',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'ARTEMISA',
                                code: '2209',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'CANDELARIA',
                                code: '2210',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'SAN CRISTOBAL',
                                code: '2211',
                                active: true,
                                state_id: province_ids[2])    

      db[:towns].insert(    name: 'PLAYA',
                                code: '2301',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'PLAZA DE LA REVOLUCION',
                                code: '2302',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'CENTRO HABANA',
                                code: '2303',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'LA HABANA VIEJA',
                                code: '2304',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'REGLA',
                                code: '2305',
                                active: true,
                                state_id: province_ids[3])  

      db[:towns].insert(    name: 'LA HABANA DEL ESTE',
                                code: '2306',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'GUANABACOA',
                                code: '2307',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'SAN MIGUEL DEL PADRON',
                                code: '2308',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'DIEZ DE OCTUBRE',
                                code: '2309',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'CERRO',
                                code: '2310',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'MARIANAO',
                                code: '2311',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'LA LISA',
                                code: '2312',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'BOYEROS',
                                code: '2313',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'ARROYO NARANJO',
                                code: '2314',
                                active: true,
                                state_id: province_ids[3])    

      db[:towns].insert(    name: 'COTORRO',
                                code: '2315',
                                active: true,
                                state_id: province_ids[3])    
      db[:towns].insert(    name: 'BEJUCAL',
                                code: '2401',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'SAN JOSE DE LAS LAJAS',
                                code: '2402',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'JARUCO',
                                code: '2403',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'SANTA CRUZ DEL NORTE',
                                code: '2404',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'MADRUGA',
                                code: '2405',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'NUEVA PAZ',
                                code: '2406',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'SAN NICOLAS',
                                code: '2407',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'GUINES',
                                code: '2408',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'MELENA DEL SUR',
                                code: '2409',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'BATABANO',
                                code: '2410',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'QUIVICAN',
                                code: '2411',
                                active: true,
                                state_id: province_ids[4])    
      db[:towns].insert(    name: 'MATANZAS',
                                code: '2501',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'CARDENAS',
                                code: '2502',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'MARTI',
                                code: '2503',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'COLON',
                                code: '2504',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'PERICO',
                                code: '2505',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'JOVELLANOS',
                                code: '2506',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'PEDRO BETANCOURT',
                                code: '2507',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'LIMONAR',
                                code: '2508',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'UNION DE REYES',
                                code: '2509',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'CIENAGA DE ZAPATA',
                                code: '2510',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'JAGUEY GRANDE',
                                code: '2511',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'CALIMETE',
                                code: '2512',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'LOS ARABOS',
                                code: '2513',
                                active: true,
                                state_id: province_ids[5])    
      db[:towns].insert(    name: 'CORRALILLO',
                                code: '2601',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'QUEMADO DE GUINES ',
                                code: '2602',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'SAGUA LA GRANDE',
                                code: '2603',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'ENCRUCIJADA',
                                code: '2604',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'CAMAJUANI',
                                code: '2605',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'CAIBARIEN',
                                code: '2606',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'REMEDIOS',
                                code: '2607',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'PLACETAS',
                                code: '2608',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'SANTA CLARA',
                                code: '2609',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'CIFUENTES',
                                code: '2610',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'SANTO DOMINGO',
                                code: '2611',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'RANCHUELO',
                                code: '2612',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'MANICARAGUA',
                                code: '2613',
                                active: true,
                                state_id: province_ids[6])    
      db[:towns].insert(    name: 'AGUADA DE PASAJEROS ',
                                code: '2701',
                                active: true,
                                state_id: province_ids[7])    
      db[:towns].insert(    name: 'RODAS',
                                code: '2702',
                                active: true,
                                state_id: province_ids[7])    
      db[:towns].insert(    name: 'PALMIRA',
                                code: '2703',
                                active: true,
                                state_id: province_ids[7])    
      db[:towns].insert(    name: 'LAJAS',
                                code: '2704',
                                active: true,
                                state_id: province_ids[7])    
      db[:towns].insert(    name: 'CRUCES',
                                code: '2705',
                                active: true,
                                state_id: province_ids[7])    
      db[:towns].insert(    name: 'CUMANAYAGUA',
                                code: '2706',
                                active: true,
                                state_id: province_ids[7])    
      db[:towns].insert(    name: 'CIENFUEGOS',
                                code: '2707',
                                active: true,
                                state_id: province_ids[7])    
      db[:towns].insert(    name: 'ABREUS',
                                code: '2708',
                                active: true,
                                state_id: province_ids[7])    
      db[:towns].insert(    name: 'YAGUAJAY',
                                code: '2801',
                                active: true,
                                state_id: province_ids[8])    
      db[:towns].insert(    name: 'JATIBONICO',
                                code: '2802',
                                active: true,
                                state_id: province_ids[8])    
      db[:towns].insert(    name: 'TAGUASCO',
                                code: '2803',
                                active: true,
                                state_id: province_ids[8])    
      db[:towns].insert(    name: 'CABAIGUAN',
                                code: '2804',
                                active: true,
                                state_id: province_ids[8])    
      db[:towns].insert(    name: 'FOMENTO',
                                code: '2805',
                                active: true,
                                state_id: province_ids[8])    
      db[:towns].insert(    name: 'TRINIDAD',
                                code: '2806',
                                active: true,
                                state_id: province_ids[8])    
      db[:towns].insert(    name: 'SANCTI SPIRITUS',
                                code: '2807',
                                active: true,
                                state_id: province_ids[8])    
      db[:towns].insert(    name: 'LA SIERPE',
                                code: '2808',
                                active: true,
                                state_id: province_ids[8])    
      db[:towns].insert(    name: 'CHAMBAS',
                                code: '2901',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'MORON',
                                code: '2902',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'BOLIVIA',
                                code: '2903',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'PRIMERO DE ENERO',
                                code: '2904',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'CIRO REDONDO',
                                code: '2905',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'FLORENCIA',
                                code: '2906',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'MAJAGUA',
                                code: '2907',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'CIEGO DE AVILA',
                                code: '2908',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'VENEZUELA',
                                code: '2909',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'BARAGUA',
                                code: '2910',
                                active: true,
                                state_id: province_ids[9])    
      db[:towns].insert(    name: 'CARLOS MANUEL DE CESPEDES',
                                code: '3001',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'ESMERALDA',
                                code: '3002',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'SIERRA DE CUBITAS',
                                code: '3003',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'MINAS',
                                code: '3004',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'NUEVITAS',
                                code: '3005',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'GUAIMARO',
                                code: '3006',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'SIBANICU',
                                code: '3007',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'CAMAGUEY',
                                code: '3008',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'FLORIDA',
                                code: '3009',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'VERTIENTES',
                                code: '3010',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'JIMAGUAYU',
                                code: '3011',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'NAJASA',
                                code: '3012',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'SANTA CRUZ DEL SUR',
                                code: '3013',
                                active: true,
                                state_id: province_ids[10])    
      db[:towns].insert(    name: 'MANATI',
                                code: '3101',
                                active: true,
                                state_id: province_ids[11])    
      db[:towns].insert(    name: 'PUERTO PADRE',
                                code: '3102',
                                active: true,
                                state_id: province_ids[11])    
      db[:towns].insert(    name: 'JESUS MENENDEZ',
                                code: '3103',
                                active: true,
                                state_id: province_ids[11])    
      db[:towns].insert(    name: 'MAJIBACOA',
                                code: '3104',
                                active: true,
                                state_id: province_ids[11])    
      db[:towns].insert(    name: 'LAS TUNAS',
                                code: '3105',
                                active: true,
                                state_id: province_ids[11])    
      db[:towns].insert(    name: 'JOBABO',
                                code: '3106',
                                active: true,
                                state_id: province_ids[11])    
      db[:towns].insert(    name: 'COLOMBIA',
                                code: '3107',
                                active: true,
                                state_id: province_ids[11])    
      db[:towns].insert(    name: 'AMANCIO',
                                code: '3108',
                                active: true,
                                state_id: province_ids[11])    
      db[:towns].insert(    name: 'GIBARA',
                                code: '3201',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'RAFAEL FREYRE',
                                code: '3202',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'BANES',
                                code: '3203',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'ANTILLA',
                                code: '3204',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'BAGUANOS',
                                code: '3205',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'HOLGUIN',
                                code: '3206',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'CALIXTO GARCIA',
                                code: '3207',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'CACOCUM',
                                code: '3208',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'URBANO NORIS',
                                code: '3209',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'CUETO',
                                code: '3210',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'MAYARI',
                                code: '3211',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'FRANK PAIS',
                                code: '3212',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'SAGUA DE TANAMO',
                                code: '3213',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'MOA',
                                code: '3214',
                                active: true,
                                state_id: province_ids[12])    
      db[:towns].insert(    name: 'RIO CAUTO',
                                code: '3301',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'CAUTO CRISTO',
                                code: '3302',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'JIGUANI',
                                code: '3303',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'BAYAMO',
                                code: '3304',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'YARA',
                                code: '3305',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'MANZANILLO',
                                code: '3306',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'CAMPECHUELA',
                                code: '3307',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'MEDIA LUNA',
                                code: '3308',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'NIQUERO',
                                code: '3309',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'PILON',
                                code: '3310',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'BARTOLOME MASO',
                                code: '3311',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'BUEY ARRIBA',
                                code: '3312',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'GUISA',
                                code: '3313',
                                active: true,
                                state_id: province_ids[13])    
      db[:towns].insert(    name: 'CONTRAMAESTRE',
                                code: '3401',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'MELLA',
                                code: '3402',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'SAN LUIS',
                                code: '3403',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'SEGUNDO FRENTE',
                                code: '3404',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'SONGO - LA MAYA',
                                code: '3405',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'SANTIAGO DE CUBA',
                                code: '3406',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'PALMA SORIANO',
                                code: '3407',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'TERCER FRENTE',
                                code: '3408',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'GUAMA',
                                code: '3409',
                                active: true,
                                state_id: province_ids[14])    
      db[:towns].insert(    name: 'EL SALVADOR',
                                code: '3501',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'MANUEL TAMES',
                                code: '3502',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'YATERAS',
                                code: '3503',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'BARACOA',
                                code: '3504',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'MAISI',
                                code: '3505',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'IMIAS',
                                code: '3506',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'SAN ANTONIO DEL SUR',
                                code: '3507',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'CAIMANERA',
                                code: '3508',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'GUANTANAMO',
                                code: '3509',
                                active: true,
                                state_id: province_ids[15])    
      db[:towns].insert(    name: 'NICETO PEREZ',
                                code: '3510',
                                active: true,
                                state_id: province_ids[15])    
    end
  end