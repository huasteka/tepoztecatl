class Stock < ApplicationRecord
  belongs_to :storage
  belongs_to :item
  has_many :operations

  validates :quantity, numericality: { greater_than_or_equal_to: 0.00, less_than: QUANTITY_LIMIT }
  validates :minimum_quantity, numericality: { less_than: QUANTITY_LIMIT, allow_nil: true }

  # The stock of an item in a storage, created on first use. Safe under concurrency
  # thanks to the unique index on (storage_id, item_id).
  def self.for(storage_id, item_id)
    find_or_create_by!(storage_id: storage_id, item_id: item_id)
  end

  def apply!(operation)
    self.quantity += operation.deposit? ? operation.quantity : -operation.quantity
    save!
  end
end
