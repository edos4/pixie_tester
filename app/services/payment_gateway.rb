class PaymentGateway
  def self.charge(amount)
    raise "Amount must be positive" if amount.nil? || amount <= 0
    { status: "success", transaction_id: SecureRandom.hex(8) }
  end
end
