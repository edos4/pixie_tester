require "rails_helper"

RSpec.describe "Orders", type: :request do
  describe "POST /orders" do
    it "creates an order with valid params" do
      product = Product.create!(name: "Widget", price: 25, sku: "WGT-005")
      InventoryItem.create!(product: product, quantity: 10)

      expect {
        post orders_path, params: { product_id: product.id, quantity: 2 }
      }.to change(Order, :count).by(1)

      expect(response).to have_http_status(:redirect)
    end
  end
end
