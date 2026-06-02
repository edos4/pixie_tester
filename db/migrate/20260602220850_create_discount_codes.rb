class CreateDiscountCodes < ActiveRecord::Migration[8.1]
  def change
    create_table :discount_codes do |t|
      t.string :code
      t.decimal :percentage
      t.boolean :active

      t.timestamps
    end
  end
end
