# frozen_string_literal: true

require 'active_support'
require 'active_support/deprecator'
require 'grape'
require 'bcrypt'
require 'logger'
require 'json'
require 'time'

# Load utils
require_relative './api/utils/config'
require_relative './api/utils/jwt_auth'
require_relative './api/utils/validators'
require_relative './api/utils/image_validator'
require_relative './api/utils/auth_middleware'

# Load tasks/services
require_relative './api/tasks/services'

# Load routes
require_relative './api/routes/v1/routes'

module API
  # Structured JSON logger
  class JsonLogger < Logger
    def format_message(severity, datetime, progname, msg)
      {
        timestamp: datetime.iso8601,
        level: severity,
        message: msg.is_a?(String) ? msg : msg.inspect,
        service: 'la_rikera_api'
      }.to_json + "\n"
    end
  end

  # Grape API class. We will inherit from it in our future controllers.
  class Root < Grape::API
    format :json
    prefix :api
    content_type :json, 'application/json'

    # Structured JSON logger
    logger JsonLogger.new($stdout)

    mount Routes::V1::API
  end
end

# Fail closed at boot when the signing secret is missing.
Utils::JwtAuth.secret_key
