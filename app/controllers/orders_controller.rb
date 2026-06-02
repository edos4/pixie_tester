class OrdersController < ApplicationController
  # BUG: Does not handle case where params[:order] is nil.
  # Calling .permit on nil raises NoMethodError.
  def create
    @order = Order.new(order_params)
    @order.total = 0
    @order.status = "pending"

    if @order.save
      CheckoutService.new(
        order: @order,
        product: Product.find(params[:product_id]),
        quantity: params[:quantity]
      ).call

      redirect_to @order, notice: "Order created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def order_params
    params.require(:order).permit(:discount_code_id)
  end
end
