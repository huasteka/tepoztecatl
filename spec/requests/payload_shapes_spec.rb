require 'rails_helper'

# Pins the JSON:API shapes the UI (tezcatlipoca) reads, so upgrades and
# refactors cannot change them unnoticed.
RSpec.describe 'API payload shapes', type: :request do
  let(:user_id) { 1 }
  let(:headers) { valid_headers }

  let(:storage) { create(:storage, code: 'S-1', name: 'Main') }
  let(:item) { create(:item, code: 'I-1', name: 'Bolt', input_quantity: 1, output_quantity: 5) }

  def deposit(quantity)
    post '/api/operations/stocks/deposit',
         params: { operation: { storage_id: storage.id, item_id: item.id, quantity: quantity } },
         headers: headers
  end

  def fetch(path)
    get path, params: {}, headers: headers
  end

  it 'keeps the item list shape' do
    item
    fetch '/api/items'

    expect(json.keys).to contain_exactly('data', 'links', 'meta')
    expect(json['data'].first.keys).to contain_exactly('id', 'type', 'attributes')
    expect(json['data'].first['type']).to eq('items')
    expect(json['data'].first['attributes']).to eq('code' => 'I-1', 'name' => 'Bolt')
    expect(json['meta']).to eq('pagination' => { 'current_page' => 1, 'total_pages' => 1, 'total_items' => 1 })
    expect(json['links'].keys).to contain_exactly('self', 'first', 'prev', 'next', 'last')
  end

  it 'keeps the item detail shape' do
    deposit(3)
    fetch "/api/items/#{item.id}"

    attributes = json['data']['attributes']
    expect(attributes.keys).to contain_exactly(
      'code', 'name', 'input_quantity', 'output_quantity', 'input_measure_unit', 'output_measure_unit'
    )
    expect(attributes['input_quantity']).to eq('1.0')
    expect(attributes['input_measure_unit'].keys).to contain_exactly('id', 'name', 'acronym')
    expect(attributes['output_measure_unit'].keys).to contain_exactly('id', 'name', 'acronym')
    expect(json['data']['relationships'].keys).to contain_exactly('stocks')
    expect(json['data']['relationships']['stocks']['data'].first.keys).to contain_exactly('id', 'type')
  end

  it 'keeps the created item shape' do
    unit = create(:measure_unit)
    post '/api/items',
         params: { code: 'I-2', name: 'Nut', input_quantity: 1, output_quantity: 2,
                   input_measure_unit_id: unit.id, output_measure_unit_id: unit.id },
         headers: headers

    expect(json['data']['attributes'].keys).to contain_exactly('code', 'name', 'input_quantity', 'output_quantity')
    expect(json['data']['relationships'].keys).to contain_exactly('input_measure_unit', 'output_measure_unit')
    expect(json['data']['relationships']['input_measure_unit']['data']['type']).to eq('measure_units')
  end

  it 'keeps the storage list shape, including nested children' do
    create(:storage, code: 'S-2', name: 'Shelf', parent: storage)
    fetch '/api/storages'

    resource = json['data'].first
    expect(resource['attributes'].keys).to contain_exactly('code', 'name', 'children')
    child = resource['attributes']['children'].first
    expect(child.keys).to contain_exactly('id', 'code', 'name', 'parent_id')
    expect(child.values_at('code', 'name', 'parent_id')).to eq([ 'S-2', 'Shelf', storage.id ])
  end

  it 'keeps the stock shape returned by a deposit' do
    deposit(15)

    expect(json['data']['type']).to eq('stocks')
    expect(json['data']['attributes']).to eq('quantity' => '15.0', 'minimum_quantity' => nil)
    expect(json['data']['relationships'].keys).to contain_exactly('storage', 'item')
  end

  it 'keeps the operation history shape' do
    deposit(15)
    fetch '/api/operations/stocks/history'

    attributes = json['data'].first['attributes']
    expect(attributes.keys).to contain_exactly('operation_type', 'quantity', 'created_at', 'stock')
    expect(attributes['operation_type']).to eq('deposit')
    expect(attributes['quantity']).to eq('15.0')
    expect(attributes['stock']).to eq(
      'minimum_quantity' => nil,
      'storage' => { 'id' => storage.id, 'name' => 'Main', 'code' => 'S-1' },
      'item' => { 'id' => item.id, 'name' => 'Bolt', 'code' => 'I-1' }
    )
  end

  it 'keeps the validation error shape' do
    post '/api/measure_units', params: { name: 'Fail' }, headers: headers

    expect(response).to have_http_status(422)
    expect(json['errors'].first.keys).to contain_exactly('status', 'title', 'detail')
    expect(json['errors'].first.values_at('status', 'title')).to eq([ 422, 'Sigla não pode ficar em branco' ])
  end

  it 'keeps the not found error shape' do
    fetch '/api/items/0'

    expect(response).to have_http_status(404)
    expect(json['errors'].first.keys).to contain_exactly('status', 'title')
  end

  it 'keeps the unauthorized error shape' do
    get '/api/items'

    expect(response).to have_http_status(401)
    expect(json).to eq('errors' => [ { 'status' => 401, 'title' => 'Token não foi encontrado' } ])
  end

  it 'keeps the unknown route error shape' do
    fetch '/api/nothing'

    expect(response).to have_http_status(404)
    expect(json).to eq('errors' => [ { 'status' => 404, 'title' => 'Not Found' } ])
  end
end
