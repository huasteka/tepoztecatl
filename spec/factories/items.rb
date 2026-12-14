FactoryBot.define do
  factory :item do
    sequence(:code) { |n| "ITEM-#{n}" }
    input_quantity { Faker::Number.decimal(l_digits: 8, r_digits: 2) }
    output_quantity { Faker::Number.decimal(l_digits: 8, r_digits: 2) }

    association :input_measure_unit, factory: :measure_unit
    association :output_measure_unit, factory: :measure_unit
  end
end
