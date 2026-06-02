require "rails_helper"

RSpec.describe Order, type: :model do
  describe "#apply_discount" do
    it "applies discount when discount_code is present" do
      code = DiscountCode.create!(code: "SAVE10", percentage: 10, active: true)
      order = Order.create!(total: 100, status: "pending", discount_code: code)

      order.apply_discount

      expect(order.total).to eq(90)
    end

    it "handles order without a discount_code" do
      order = Order.create!(total: 100, status: "pending")

      expect { order.apply_discount }.not_to raise_error
    end
  end

  describe "#discounted_total" do
    it "returns total minus discount when code exists" do
      code = DiscountCode.create!(code: "SAVE20", percentage: 20, active: true)
      order = Order.create!(total: 200, status: "pending", discount_code: code)

      expect(order.discounted_total).to eq(160)
    end

    it "returns total when no discount code" do
      order = Order.create!(total: 200, status: "pending")

      expect(order.discounted_total).to eq(200)
    end
  end
end
