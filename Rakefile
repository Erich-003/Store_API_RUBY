# frozen_string_literal: true

require 'rake/testtask'
require 'sequel'
require './api/tasks/services'
require './api/tasks/seeder'

task default: :test

Rake::TestTask.new do |task|
  task.libs << 'test'
  task.pattern = 'test/**/test_*\.rb'
  task.warning = false
end

namespace :db do
  desc 'Perform migration up to latest migration available'
  task :migrate do
    Sequel.extension :migration
    Sequel::Migrator.run(Services[:database], 'api/database/migrations')
  end

  desc 'Rollback the last migration, or STEP migrations when STEP is set'
  task :rollback do
    Sequel.extension :migration
    db = Services[:database]
    current = db.table_exists?(:schema_info) ? db[:schema_info].get(:version).to_i : 0
    step = Integer(ENV.fetch('STEP', 1))
    target = [current - step, 0].max
    Sequel::Migrator.run(db, 'api/database/migrations', target: target)
  end

  desc 'Run database seeds'
  task :seed, :environment do |_task, args|
    Seeder.run_seeds!(args[:environment])
  end
end
