# Records one deposit into, or withdrawal from, a stock and applies it to the quantity
class StockMovement
  def self.call(stock:, type:, quantity:)
    new(stock, type, quantity).call
  end

  def initialize(stock, type, quantity)
    @stock = stock
    @type = type
    @quantity = quantity
  end

  def call
    # Row lock: with_lock re-reads the quantity, so concurrent movements queue up
    @stock.with_lock do
      operation = @stock.operations.create!(operation_type: @type, quantity: @quantity)
      @stock.apply!(operation)
      operation
    end
  end
end
