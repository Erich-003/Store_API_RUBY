# frozen_string_literal: true

require './api/tasks/service_config'
require 'rake'
require 'rack/cors'

use Rack::Cors do
  allow do
    origins '*'
    resource '*', headers: :any, methods: %i[get post options put patch delete]
  end
end

load 'Rakefile'
puts 'Running migrations'
Rake::Task['db:migrate'].invoke

puts 'Running seeds'
Rake::Task['db:seed'].invoke

require File.expand_path('application', __dir__)
run API::Root
