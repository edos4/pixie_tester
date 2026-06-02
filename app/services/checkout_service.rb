class CheckoutService
  def initialize(order:, product:, quantity:)
    @order = order
    @product = product
    @quantity = quantity
  end

  def call
    charge_payment
    decrease_inventory
  end

  private

  # BUG: Processes payment BEFORE checking if inventory is available.
  # Should check stock first, only charge if sufficient.
  def charge_payment
    amount = @product.price * @quantity
    PaymentGateway.charge(amount)
    @order.update!(total: amount, status: "paid")
  end

  def decrease_inventory
    item = InventoryItem.find_by!(product: @product)
    # BUG: doesn't check if item.quantity >= @quantity before decrementing
    item.update!(quantity: item.quantity - @quantity)
  end
end
