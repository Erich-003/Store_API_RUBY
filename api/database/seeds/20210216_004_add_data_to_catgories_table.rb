# frozen_string_literal: true

Sequel.seed(:development, :test) do
  def run
    db = Services[:database]
    return if db[:categories].count.positive?

    [
      'Computadoras',
      'Teléfonos',
      'Electrodomésticos',
      'Arte y artesanías',
      'Belleza y cuidado personal',
      'Libros',
      'Servicios'
    ].each do |name|
      db[:categories].insert(name: name, parent_id: nil, active: true)
    end
  end
end
