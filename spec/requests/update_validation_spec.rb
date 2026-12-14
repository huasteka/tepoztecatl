require 'rails_helper'

RSpec.describe 'Invalid updates', type: :request do
  let(:user_id) { 1 }
  let(:headers) { valid_headers }

  def update(path, params)
    put path, params: params, headers: headers
  end

  it 'rejects a blank storage name' do
    update "/api/storages/#{create(:storage).id}", { name: '' }

    expect(response).to have_http_status(422)
  end

  it 'rejects a blank measure unit name' do
    update "/api/measure_units/#{create(:measure_unit).id}", { name: '' }

    expect(response).to have_http_status(422)
  end

  it 'rejects a blank item code' do
    update "/api/items/#{create(:item).id}", { code: '' }

    expect(response).to have_http_status(422)
  end

  it 'rejects an item measure unit that does not exist' do
    update "/api/items/#{create(:item).id}", { input_measure_unit_id: 0 }

    expect(response).to have_http_status(422)
  end

  it 'rejects a minimum quantity too large for the column' do
    post "/api/operations/stocks/#{create(:stock).id}/set_minimum",
         params: { minimum_quantity: 10_000_000_000 }, headers: headers

    expect(response).to have_http_status(422)
  end

  it 'reports a missing measure unit once' do
    post '/api/items', params: { code: 'X', input_quantity: 1, output_quantity: 1 }, headers: headers

    expect(json['errors'].pluck('title')).to eq([
      'Unidade de medida de entrada é obrigatório(a)',
      'Unidade de medida de saída é obrigatório(a)'
    ])
  end

  it 'keeps the measure units an item update does not mention' do
    item = create(:item)

    update "/api/items/#{item.id}", { name: 'Renamed' }

    expect(response).to have_http_status(204)
    expect(item.reload.name).to eq('Renamed')
    expect(item.input_measure_unit).to be_present
  end
end
