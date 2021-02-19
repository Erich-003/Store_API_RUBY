# frozen_string_literal: true

require 'dry-container'
require 'dry-auto_inject'
require 'sequel'
# require './api/utils/id_generator'
# require './api/utils/locations_client'
require 'google/cloud/pubsub'

require_relative 'service_config'

# Maintains the services in memory or creates them accordingly
class Services
  extend Dry::Container::Mixin

  register :database, memoize: true do
    configuration = ServiceConfig[:configuration]

    Sequel.connect(adapter: 'postgres',
                   host: configuration['DB_HOST'],
                   database: configuration['DB_DATABASE'],
                   user: configuration['DB_USER'],
                   password: configuration['DB_PASSWORD'])
  end

  register :uuid_generator, memoize: true do
    UUIDGenerator.instance
  end

  register :locations_client, memoize: true do
    configuration = ServiceConfig[:configuration]
    LocationsClient.new(configuration['LOCATIONS_SERVICE_URL'])
  end

  # :nocov:
  register :pubsub_client, memoize: true do
    Google::Cloud::PubSub.new
  end
  # :nocov:
end

ServicesContainer = Dry::AutoInject(Services)
