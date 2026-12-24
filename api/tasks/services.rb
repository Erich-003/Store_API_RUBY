# frozen_string_literal: true

require 'dry-container'
require 'sequel'
require 'bcrypt'
require 'logger'
require_relative 'service_config'

# Maintains the services in memory or creates them accordingly
class Services
  extend Dry::Container::Mixin

  register :database, memoize: true do
    configuration = ServiceConfig[:configuration]

    required = %w[DB_HOST DB_DATABASE DB_USER DB_PASSWORD]
    missing = required.select { |key| configuration[key].to_s.strip.empty? }
    raise "Missing database configuration: #{missing.join(', ')}" unless missing.empty?

    Sequel.connect(
      adapter: 'postgres',
      host: configuration['DB_HOST'],
      database: configuration['DB_DATABASE'],
      user: configuration['DB_USER'],
      password: configuration['DB_PASSWORD'],
      max_connections: Integer(configuration['DB_MAX_CONNECTIONS'] || 20),
      pool_timeout: Integer(configuration['DB_POOL_TIMEOUT'] || 10),
      connect_timeout: Integer(configuration['DB_CONNECT_TIMEOUT'] || 5),
      encoding: 'utf8',
      use_iso_date_format: true,
      logger: configuration['DB_LOG_QUERIES'] == 'true' ? Logger.new($stdout) : nil
    )
  end

  register :bcrypt, memoize: true do
    BCrypt
  end
end
