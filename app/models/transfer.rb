class Transfer < ApplicationRecord
  belongs_to :withdraw_operation, class_name: "Operation"
  belongs_to :deposit_operation, class_name: "Operation"
end
