require "rails_helper"

RSpec.describe Product, type: :model do
  describe "#price_with_tax" do
    it "adds tax to price" do
      product = Product.create!(name: "Widget", price: 100, sku: "WGT-001")

      expect(product.price_with_tax).to eq(108)
    end
  end

  describe "#price_with_tax_buggy" do
    it "returns total price including tax" do
      product = Product.create!(name: "Widget", price: 100, sku: "WGT-002")

      result = product.price_with_tax_buggy

      expect(result).to eq(108)
    end
  end
end
