FactoryBot.define do
  factory :operation do
    quantity { Faker::Number.decimal(l_digits: 8, r_digits: 2) }
    association :stock, factory: :stock
  end
end
