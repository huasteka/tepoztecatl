class Item < ApplicationRecord
  belongs_to :input_measure_unit, :class_name => 'MeasureUnit'
  belongs_to :output_measure_unit, :class_name => 'MeasureUnit'

  has_many :stocks, dependent: :restrict_with_error

  validates_presence_of :code, :input_quantity, :output_quantity, :input_measure_unit, :output_measure_unit
  validates_uniqueness_of :code
  validates :input_quantity, :output_quantity, numericality: { less_than: QUANTITY_LIMIT }, allow_nil: true
end
