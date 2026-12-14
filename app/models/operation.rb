class Operation < ApplicationRecord
  belongs_to :stock
  enum :operation_type, { deposit: 0, withdraw: 1 }

  validates_presence_of :operation_type, :quantity, :stock
  validates :quantity, numericality: { greater_than: 0, less_than: QUANTITY_LIMIT }, allow_nil: true
end