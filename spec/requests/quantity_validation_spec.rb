require 'rails_helper'

RSpec.describe 'Operation quantities', type: :request do
  let(:user_id) { 1 }
  let(:headers) { valid_headers }
  let(:item) { create(:item) }
  let(:storage) { create(:storage) }
  let!(:stock) { create(:stock, storage: storage, item: item, quantity: 20) }

  def deposit(quantity)
    post '/api/operations/stocks/deposit',
         params: { operation: { storage_id: storage.id, item_id: item.id, quantity: quantity } },
         headers: headers
  end

  [ -5, 0, 0.001, 10_000_000_000 ].each do |quantity|
    it "rejects a deposit of #{quantity}" do
      deposit(quantity)

      expect(response).to have_http_status(422)
      expect(stock.reload.quantity).to eq(20)
      expect(Operation.count).to eq(0)
    end
  end

  %i[from_storage_id to_storage_id item_id quantity].each do |field|
    it "rejects a transfer without #{field}" do
      transfer = { from_storage_id: storage.id, to_storage_id: create(:storage).id, item_id: item.id, quantity: 1 }

      post '/api/operations/stocks/transfer', params: { transfer: transfer.except(field) }, headers: headers

      expect(response).to have_http_status(422)
      expect(stock.reload.quantity).to eq(20)
    end
  end

  it 'rejects a transfer of nothing' do
    post '/api/operations/stocks/transfer',
         params: { transfer: { from_storage_id: storage.id, to_storage_id: create(:storage).id,
                               item_id: item.id, quantity: 0 } },
         headers: headers

    expect(response).to have_http_status(422)
    expect(Operation.count).to eq(0)
  end
end
