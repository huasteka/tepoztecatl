class Operation < ApplicationRecord
  belongs_to :stock
  enum :operation_type, { deposit: 0, withdraw: 1 }

  validates_presence_of :operation_type, :quantity, :stock
end