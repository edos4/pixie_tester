class AllowNullDiscountCodeIdInOrders < ActiveRecord::Migration[8.1]
  def change
    change_column_null :orders, :discount_code_id, true
  end
end
