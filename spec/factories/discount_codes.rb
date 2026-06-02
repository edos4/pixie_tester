FactoryBot.define do
  factory :discount_code do
    sequence(:code) { |n| "SAVE#{n * 10}" }
    percentage { 10 }
    active { true }
  end
end
