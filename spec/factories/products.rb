FactoryBot.define do
  factory :product do
    sequence(:name) { |n| "Product #{n}" }
    price { 100 }
    sequence(:sku) { |n| "SKU-#{n.to_s.rjust(4, '0')}" }
  end
end
