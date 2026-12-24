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

  # Historical seed order. Town rows refer to these positions, then resolve the
  # position to the state_id stored for that province code.
  PROVINCES = [
    [1, 'PINAR DEL RIO', '21'],
    [2, 'ARTEMISA', '22'],
    [3, 'LA HABANA', '23'],
    [4, 'MAYABEQUE', '24'],
    [5, 'MATANZAS', '25'],
    [6, 'VILLA CLARA', '26'],
    [7, 'CIENFUEGOS', '27'],
    [8, 'SANCTI SPIRITUS', '28'],
    [9, 'CIEGO DE AVILA', '29'],
    [10, 'CAMAGUEY', '30'],
    [11, 'LAS TUNAS', '31'],
    [12, 'HOLGUIN', '32'],
    [13, 'GRANMA', '33'],
    [14, 'SANTIAGO DE CUBA', '34'],
    [15, 'GUANTANAMO', '35'],
    [16, 'ISLA DE LA JUVENTUD', '4001']
  ].freeze

  class << self
    def run_seeds!(environment = nil)
      environment ||= DEFAULT_ENVIRONMENT
      Sequel::Seed.setup(environment)
      reset_serials_for_empty_tables!
      # sequel-seed records a filename even when the old provinces seed returned
      # without inserting. A later db:seed then skips that file, so missing
      # province rows have to be restored here before towns are seeded.
      ensure_provinces!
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

    def ensure_provinces!
      db = Services[:database]
      return unless db.table_exists?(:states)

      PROVINCES.each do |seed_id, name, code|
        next if db[:states].where(code: code).count.positive?

        row = { name: name, code: code, active: true }
        row[:state_id] = seed_id if db[:states].where(state_id: seed_id).count.zero?
        db[:states].insert(row)
      end

      sequence = db.get(Sequel.function(:pg_get_serial_sequence, 'states', 'state_id'))
      max_id = db[:states].max(:state_id)
      db.run("SELECT setval(#{db.literal(sequence)}::regclass, #{max_id.to_i}, true)") if sequence && max_id
    end
  end
end
