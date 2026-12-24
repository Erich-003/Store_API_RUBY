# frozen_string_literal: true

require './test/test_helper'

class TestSeeds < Test
  def test_town_seed_uses_existing_province_ids
    database[:ads].delete
    database[:towns].delete
    database[:states].update(state_id: Sequel[:state_id] + 32)
    database[:schema_seeds].where(filename: [
      '20201115_001_add_data_to_provinces_table.rb',
      '20201115_002_add_data_to_towns_table.rb',
      '20210217_005_add_data_to_ads_table.rb'
    ]).delete

    Seeder.run_seeds!(:test)

    assert_equal 16, database[:states].count
    assert_equal 167, database[:towns].count
    pinar = database[:states].where(code: '21').get(:state_id)
    sandino = database[:towns].where(code: '2101').first
    assert_equal pinar, sandino[:state_id]
    refute_equal 1, pinar
    assert_equal 12, database[:ads].count
  end

  def test_seed_restores_provinces_when_previous_seed_was_recorded
    database[:ads].delete
    database[:towns].delete
    database[:states].delete
    database[:schema_seeds].where(filename: [
      '20201115_002_add_data_to_towns_table.rb',
      '20210217_005_add_data_to_ads_table.rb'
    ]).delete
    database[:schema_seeds].insert(filename: '20201115_001_add_data_to_provinces_table.rb') unless database[:schema_seeds].where(filename: '20201115_001_add_data_to_provinces_table.rb').count.positive?

    Seeder.run_seeds!(:test)

    assert_equal 16, database[:states].where(code: Seeder::PROVINCES.map { |_, _, code| code }).count
    assert_equal 167, database[:towns].count
    pinar = database[:states].where(code: '21').get(:state_id)
    sandino = database[:towns].where(code: '2101').first
    assert_equal pinar, sandino[:state_id]
    assert_equal 12, database[:ads].count
  end

  def test_seed_adds_missing_province_codes_beside_unrelated_states
    database[:ads].delete
    database[:towns].delete
    database[:states].delete
    database[:states].insert(state_id: 33, name: 'OLD PROVINCE', code: '99', active: true)
    database[:states].insert(state_id: 34, name: 'OTHER', code: '98', active: true)
    database[:schema_seeds].where(filename: [
      '20201115_002_add_data_to_towns_table.rb',
      '20210217_005_add_data_to_ads_table.rb'
    ]).delete
    database[:schema_seeds].insert(filename: '20201115_001_add_data_to_provinces_table.rb') unless database[:schema_seeds].where(filename: '20201115_001_add_data_to_provinces_table.rb').count.positive?

    Seeder.run_seeds!(:test)

    assert_equal 33, database[:states].where(code: '99').get(:state_id)
    assert_equal 34, database[:states].where(code: '98').get(:state_id)
    assert_equal 16, database[:states].where(code: Seeder::PROVINCES.map { |_, _, code| code }).count
    assert_equal 167, database[:towns].count
    pinar = database[:states].where(code: '21').get(:state_id)
    sandino = database[:towns].where(code: '2101').first
    assert_equal pinar, sandino[:state_id]
    refute_equal 33, pinar
  end
end
