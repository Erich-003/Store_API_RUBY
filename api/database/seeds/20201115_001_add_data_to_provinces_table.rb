# frozen_string_literal: true

Sequel.seed(:development, :test) do
  def run
    db = Services[:database]
    # Historical seed order. Town rows refer to these positions, not to whatever
    # serial value PostgreSQL assigned on a previous insert.
    provinces = [
      [1, 'PINAR DEL RIO', '21'],
      [2, 'ARTEMISA', '22'],
      [3, 'LA HABANA', '23'],
      [4, 'MAYABEQUE', '24'],
      [5, 'MATANZAS', '25'],
      [6, 'VILLA CLARA', '26'],
      [7, 'CIENFUEGOS', '27'],
      [8, 'SANCTI SPIRITUS', '28'],
      [9, 'CIEGO DE AVILA', '29'],
      [10, 'CAMAGUEY', '30'],
      [11, 'LAS TUNAS', '31'],
      [12, 'HOLGUIN', '32'],
      [13, 'GRANMA', '33'],
      [14, 'SANTIAGO DE CUBA', '34'],
      [15, 'GUANTANAMO', '35'],
      [16, 'ISLA DE LA JUVENTUD', '4001']
    ]

    provinces.each do |seed_id, name, code|
      next if db[:states].where(code: code).count.positive?

      row = { name: name, code: code, active: true }
      row[:state_id] = seed_id if db[:states].where(state_id: seed_id).count.zero?
      db[:states].insert(row)
    end

    sequence = db.get(Sequel.function(:pg_get_serial_sequence, 'states', 'state_id'))
    max_id = db[:states].max(:state_id)
    db.run("SELECT setval(#{db.literal(sequence)}::regclass, #{max_id.to_i}, true)") if sequence && max_id
  end
end
