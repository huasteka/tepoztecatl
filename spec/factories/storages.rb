FactoryBot.define do
  factory :storage do
    code { Faker::Number.number(digits: 10) }
    name { Faker::Lorem.word }
  end
end
