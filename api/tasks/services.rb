# frozen_string_literal: true

require 'dry-container'
require 'sequel'
require 'bcrypt'
require_relative 'service_config'

# Maintains the services in memory or creates them accordingly
class Services
  extend Dry::Container::Mixin

  register :database, memoize: true do
    configuration = ServiceConfig[:configuration]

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
      # Enable prepared statements for security/performance
      use_iso_date_format: true,
      # Log queries in development
      logger: configuration['DB_LOG_QUERIES'] == 'true' ? Logger.new($stdout) : nil
    )
  end

  register :bcrypt, memoize: true do
    BCrypt
  end

  # :nocov:
  register :uuid_generator, memoize: true do
    UUIDGenerator.instance
  end

  register :locations_client, memoize: true do
    configuration = ServiceConfig[:configuration]
    LocationsClient.new(configuration['LOCATIONS_SERVICE_URL'])
  end

  register :pubsub_client, memoize: true do
    Google::Cloud::PubSub.new
  end
  # :nocov:
end

# ServicesContainer = Dry::AutoInject(Services)  # Removed: dry-auto_inject not needed