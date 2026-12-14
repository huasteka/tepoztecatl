class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true

  # Quantities are numeric(12, 2): anything from this up overflows the column
  QUANTITY_LIMIT = 10**10
end
