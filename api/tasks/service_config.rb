# frozen_string_literal: true

require 'dry-container'
require 'dry-auto_inject'
require './api/utils/config'

require 'dotenv'
# Load .env without overriding variables already present in the process.
Dotenv.load

# Configuration container.
class ServiceConfig
  extend Dry::Container::Mixin

  register :configuration, memoize: true do
    Config.load_config
  end
end

ConfigContainer = Dry::AutoInject(ServiceConfig)
