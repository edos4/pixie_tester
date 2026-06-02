class Order < ApplicationRecord
  belongs_to :discount_code, optional: true

  validates :total, presence: true
  validates :status, presence: true

  # BUG: discount_code may be nil — calling .percentage on nil raises NoMethodError
  def apply_discount
    self.total = total - (total * discount_code.percentage / 100)
    save!
  end

  def discounted_total
    return total unless discount_code
    total - (total * discount_code.percentage / 100)
  end
end
