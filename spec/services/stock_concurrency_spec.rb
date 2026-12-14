require 'rails_helper'

# Real concurrent transactions, so no wrapping test transaction
RSpec.describe 'Concurrent stock movements' do
  self.use_transactional_tests = false

  let!(:item) { create(:item) }
  let!(:first) { create(:stock, item: item, quantity: 10) }
  let!(:second) { create(:stock, item: item, quantity: 10) }

  after do
    [ Transfer, Operation, Stock, Item, MeasureUnit, Storage ].each(&:delete_all)
  end

  def in_parallel(*jobs)
    jobs.map do |job|
      Thread.new { ActiveRecord::Base.connection_pool.with_connection { job.call } }
    end.map(&:value)
  end

  it 'does not lose an update when two withdrawals start from the same quantity' do
    both_loaded = Concurrent::CyclicBarrier.new(2)
    withdraw = lambda do
      stock = Stock.find(first.id)
      both_loaded.wait(5)
      StockMovement.call(stock: stock, type: :withdraw, quantity: 8)
      :withdrawn
    rescue ActiveRecord::RecordInvalid
      :refused
    end

    expect(in_parallel(withdraw, withdraw)).to contain_exactly(:withdrawn, :refused)
    expect(first.reload.quantity).to eq(2)
    expect(first.operations.count).to eq(1)
  end

  it 'creates a single stock when two requests need a new one at once' do
    storage = create(:storage)
    both_missed = Concurrent::CyclicBarrier.new(2)
    allow_any_instance_of(ActiveRecord::Relation).to receive(:create_or_find_by!).and_wrap_original do |original, *args|
      both_missed.wait(2)
      original.call(*args)
    end
    find = -> { Stock.for(storage.id, item.id).id }

    ids = in_parallel(find, find)

    expect(ids.uniq.size).to eq(1)
    expect(Stock.where(storage_id: storage.id).count).to eq(1)
  end

  it 'does not deadlock on transfers in opposite directions' do
    # Hold each transfer between its two movements long enough for the other to start
    both_withdrew = Concurrent::CyclicBarrier.new(2)
    allow(StockMovement).to receive(:call).and_wrap_original do |original, **movement|
      original.call(**movement).tap { both_withdrew.wait(1) if movement[:type] == :withdraw }
    end

    transfer = lambda do |from, to|
      -> { StockTransfer.call(item_id: item.id, from_storage_id: from.storage_id, to_storage_id: to.storage_id, quantity: 1) }
    end

    expect { in_parallel(transfer.call(first, second), transfer.call(second, first)) }.not_to raise_error
    expect([ first, second ].map { |stock| stock.reload.quantity }).to eq([ 10, 10 ])
  end
end
