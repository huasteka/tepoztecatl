class Item < ApplicationRecord
  belongs_to :input_measure_unit, class_name: "MeasureUnit"
  belongs_to :output_measure_unit, class_name: "MeasureUnit"
  has_many :stocks, dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true
  validates :input_quantity, :output_quantity, presence: true,
                                               numericality: { less_than: QUANTITY_LIMIT, allow_nil: true }
end
