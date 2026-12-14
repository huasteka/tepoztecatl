FactoryBot.define do
  factory :stock do
    quantity { Faker::Number.decimal(l_digits: 8, r_digits: 2) }
    minimum_quantity { Faker::Number.decimal(l_digits: 8, r_digits: 2) }

    association :storage, factory: :storage
    association :item, factory: :item
  end
end
