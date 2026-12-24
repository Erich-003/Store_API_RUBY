# frozen_string_literal: true

require './api/tasks/seeder'

Sequel.seed(:development, :test) do
  def run
    Seeder.ensure_provinces!
  end
end
