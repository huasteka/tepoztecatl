# Moves a quantity of an item from one storage to another, all or nothing
class StockTransfer
  def self.call(item_id:, from_storage_id:, to_storage_id:, quantity:)
    new(item_id, from_storage_id, to_storage_id, quantity).call
  end

  def initialize(item_id, from_storage_id, to_storage_id, quantity)
    @item_id = item_id
    @from_storage_id = from_storage_id
    @to_storage_id = to_storage_id
    @quantity = quantity
  end

  def call
    ActiveRecord::Base.transaction do
      source = stock_in(@from_storage_id)
      target = stock_in(@to_storage_id)
      lock_in_id_order(source, target)

      Transfer.create!(
        withdraw_operation: StockMovement.call(stock: source, type: :withdraw, quantity: @quantity),
        deposit_operation: StockMovement.call(stock: target, type: :deposit, quantity: @quantity)
      )
    end
  end

  private

  def stock_in(storage_id)
    Stock.find_or_create_stock(storage_id, @item_id)
  end

  # Opposite transfers would deadlock if each locked its own source first
  def lock_in_id_order(*stocks)
    Stock.where(id: stocks.map(&:id)).order(:id).lock.load
  end
end
