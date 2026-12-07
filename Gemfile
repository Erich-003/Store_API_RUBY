# frozen_string_literal: true

source 'https://rubygems.org' do
  # Core Ruby
  gem 'base64'
  gem 'json', '~> 2.2'

  # Web framework
  gem 'grape', '~> 1.5'
  gem 'grape-entity'
  gem 'grape-swagger', '~> 1.5'
  gem 'grape-swagger-entity', '~> 0.5'
  gem 'puma', '~> 4.0'
  gem 'rack-cors'
  gem 'rack-attack', '~> 6.6'

  # Database
  gem 'pg', '~> 1.1'
  gem 'sequel', '~> 5.41'
  gem 'sequel_postgresql_triggers', '~> 1.5'
  gem 'sequel-seed', '~> 1.1'

  # Authentication & Security
  gem 'bcrypt', '~> 3.1'
  gem 'jwt'

  # Validation
  gem 'dry-validation', '~> 1.10'
  gem 'dry-schema', '~> 1.13'

  # Configuration
  gem 'dotenv', '~> 2.7'

  # Timezone
  gem 'tzinfo'
  gem 'tzinfo-data'

  # Development
  group :development, :test do
    gem 'byebug'
    gem 'pry'
    gem 'rb-readline'
  end

  group :development do
    gem 'rubocop'
  end

  # Testing
  group :test do
    gem 'colorize', '~> 0.8'
    gem 'faker', '~> 1.8'
    gem 'minitest', '~> 5.11'
    gem 'minitest-reporters', '~> 1.3'
    gem 'mocha', '1.5.0'
    gem 'rack-test', '~> 1.1'
    gem 'simplecov', require: false
    gem 'webmock', '~> 3.0'
  end
end