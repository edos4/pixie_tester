class Product < ApplicationRecord
  has_many :inventory_items, dependent: :destroy

  validates :name, :price, :sku, presence: true
  validates :sku, uniqueness: true

  TAX_RATE = 0.08

  def price_with_tax
    price + tax_amount
  end

  def tax_amount
    price * TAX_RATE
  end

  # BUG: Returns price multiplied by rate instead of adding tax to price.
  # Should be price * (1 + TAX_RATE) but uses price * TAX_RATE directly.
  def price_with_tax_buggy
    price * TAX_RATE
  end
end
