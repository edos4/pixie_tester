FactoryBot.define do
  factory :inventory_item do
    product
    quantity { 10 }
  end
end
