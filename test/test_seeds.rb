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
end
