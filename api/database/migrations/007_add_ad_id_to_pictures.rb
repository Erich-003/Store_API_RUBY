# frozen_string_literal: true

# pictures.ad_id and its foreign key are created in 006. This migration is kept
# so existing schema_info versions stay sequential, but it is a no-op.
Sequel.migration do
  up do
  end

  down do
  end
end
