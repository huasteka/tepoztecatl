class MeasureUnit < ApplicationRecord
  has_many :input_items, class_name: "Item", foreign_key: :input_measure_unit_id,
                         inverse_of: :input_measure_unit, dependent: :restrict_with_error
  has_many :output_items, class_name: "Item", foreign_key: :output_measure_unit_id,
                          inverse_of: :output_measure_unit, dependent: :restrict_with_error

  validates :name, presence: true
  validates :acronym, presence: true, uniqueness: true
end
