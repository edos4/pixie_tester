FactoryBot.define do
  factory :order do
    discount_code { nil }
    total { 100 }
    status { "pending" }
  end
end
