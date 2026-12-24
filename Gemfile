# frozen_string_literal: true

source 'https://rubygems.org'

# Ruby 3.1+ is required by the updated lockfile. The previous lock pinned
# base64 0.1.0, which only installs on Ruby < 2.8.
ruby '>= 3.1.0'

# Core Ruby
gem 'base64', '>= 0.2.0'
# json 2.5.x native builds fail on Ruby 3.2; stay on json 2.x.
gem 'json', '~> 2.6'

# Web framework — keep the 1.5 / 4.x lines already used by this API
gem 'grape', '~> 1.5.0'
# grape 1.5.3 does not pin ActiveSupport. 6.1 fails on Ruby 3.2; 8.x is an unrelated major.
gem 'activesupport', '~> 7.1.0'
gem 'grape-entity', '~> 0.10.0'
gem 'grape-swagger', '~> 1.5.0'
gem 'grape-swagger-entity', '~> 0.5.0'
gem 'puma', '~> 4.3'
gem 'rack', '~> 2.2'
gem 'rack-cors', '~> 1.1'
gem 'rack-attack', '~> 6.6'

# Database
gem 'pg', '~> 1.2'
gem 'sequel', '~> 5.41'
gem 'sequel_postgresql_triggers', '~> 1.5'
gem 'sequel-seed', '~> 1.1'
gem 'rake', '~> 13.0'

# Authentication & Security
gem 'bcrypt', '~> 3.1'
gem 'jwt', '~> 2.7'

# Validation
gem 'dry-validation', '~> 1.10'
gem 'dry-schema', '~> 1.13'

# Used by api/tasks/service_config.rb and services.rb
gem 'dry-container', '~> 0.7'
gem 'dry-auto_inject', '~> 0.7'

# Configuration
gem 'dotenv', '~> 2.7'

# Timezone
gem 'tzinfo', '~> 2.0'
gem 'tzinfo-data'

# Development
group :development, :test do
  gem 'byebug', '~> 11.1'
  gem 'pry', '~> 0.14'
  gem 'rb-readline', '~> 0.5'
end

group :development do
  gem 'rubocop', '~> 1.50', require: false
end

# Testing
group :test do
  gem 'colorize', '~> 0.8'
  gem 'faker', '~> 1.8'
  gem 'minitest', '~> 5.14'
  gem 'minitest-reporters', '~> 1.4'
  gem 'mocha', '~> 1.13'
  gem 'rack-test', '~> 1.1'
  gem 'simplecov', '~> 0.21', require: false
  gem 'webmock', '~> 3.11'
end
