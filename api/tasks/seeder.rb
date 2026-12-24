# frozen_string_literal: true

require 'sequel'
require 'sequel/extensions/seed'

require './api/tasks/services'

class Seeder
  SEEDS_PATH = './api/database/seeds'
  DEFAULT_ENVIRONMENT = :development

  # Town, ad, and test fixtures assume the first row of an empty table gets id 1.
  # PostgreSQL sequences keep advancing after a rolled-back insert, so an empty
  # table must rewind its serial before the seeds run again.
  SERIAL_COLUMNS = {
    users: :user_id,
    ads: :ad_id,
    categories: :category_id,
    states: :state_id,
    towns: :town_id,
    pictures: :picture_id
  }.freeze

  class << self
    def run_seeds!(environment = nil)
      environment ||= DEFAULT_ENVIRONMENT
      Sequel::Seed.setup(environment)
      reset_serials_for_empty_tables!
      Sequel::Seeder.apply(Services[:database], SEEDS_PATH)
    end

    def reset_serials_for_empty_tables!
      db = Services[:database]
      SERIAL_COLUMNS.each do |table, column|
        next unless db.table_exists?(table)
        next if db[table].count.positive?

        sequence = db.get(Sequel.function(:pg_get_serial_sequence, table.to_s, column.to_s))
        next if sequence.nil? || sequence.to_s.empty?

        db.run("SELECT setval(#{db.literal(sequence)}::regclass, 1, false)")
      end
    end
  end
end
