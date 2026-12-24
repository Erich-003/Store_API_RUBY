# frozen_string_literal: true

require 'bcrypt'

# Local bootstrap admin. Limited to development and test.
Sequel.seed(:development, :test) do
  def run
    db = Services[:database]
    return if db[:users].where(phone: '555000111').count.positive?

    password_hash = BCrypt::Password.create('admin123', cost: 12)

    db[:users].insert(
      name: 'Admin User',
      phone: '555000111',
      email: 'admin@example.com',
      password_hash: password_hash,
      roll: 'admin',
      active: true
    )
  end
end
