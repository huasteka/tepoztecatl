class Operation < ApplicationRecord
  belongs_to :stock

  enum :operation_type, { deposit: 0, withdraw: 1 }

  validates :operation_type, presence: true
  validates :quantity, presence: true,
                       numericality: { greater_than: 0, less_than: QUANTITY_LIMIT, allow_nil: true }
end
