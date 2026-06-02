require "rails_helper"

RSpec.describe CheckoutService do
  describe "#call" do
    it "charges payment and decreases inventory" do
      product = Product.create!(name: "Widget", price: 50, sku: "WGT-003")
      InventoryItem.create!(product: product, quantity: 5)
      order = Order.create!(total: 0, status: "pending")

      expect(PaymentGateway).to receive(:charge).with(150)
      described_class.new(order: order, product: product, quantity: 3).call

      expect(order.reload.status).to eq("paid")
      expect(product.inventory_items.first.quantity).to eq(2)
    end

    it "does not charge if insufficient inventory" do
      product = Product.create!(name: "Widget", price: 50, sku: "WGT-004")
      InventoryItem.create!(product: product, quantity: 1)
      order = Order.create!(total: 0, status: "pending")

      expect {
        described_class.new(order: order, product: product, quantity: 5).call
      }.to raise_error(RuntimeError, /insufficient inventory/)
    end
  end
end
