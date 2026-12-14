require 'rails_helper'

RSpec.describe 'Deleting records that are in use', type: :request do
  let(:user_id) { 1 }
  let(:headers) { valid_headers }

  def destroy(path)
    delete path, headers: headers
  end

  def expect_refusal(title)
    expect(response).to have_http_status(422)
    expect(json['errors'].first.values_at('status', 'title'))
      .to eq([ 422, "Não é possível excluir o registro pois existem #{title} dependentes" ])
  end

  it 'refuses to delete a measure unit used as input by an item' do
    unit = create(:item).input_measure_unit

    destroy "/api/measure_units/#{unit.id}"

    expect_refusal('itens de entrada')
    expect(MeasureUnit.exists?(unit.id)).to be(true)
  end

  it 'refuses to delete a measure unit used as output by an item' do
    unit = create(:item).output_measure_unit

    destroy "/api/measure_units/#{unit.id}"

    expect_refusal('itens de saída')
  end

  it 'refuses to delete an item that has stock' do
    item = create(:stock).item

    destroy "/api/items/#{item.id}"

    expect_refusal('estoques')
    expect(Item.exists?(item.id)).to be(true)
  end

  it 'refuses to delete a storage that has stock' do
    storage = create(:stock).storage

    destroy "/api/storages/#{storage.id}"

    expect_refusal('estoques')
    expect(Storage.exists?(storage.id)).to be(true)
  end

  it 'refuses to delete a storage whose child has stock, keeping both' do
    parent = create(:storage)
    child = create(:storage, parent: parent)
    create(:stock, storage: child)

    destroy "/api/storages/#{parent.id}"

    expect_refusal('estoques')
    expect(Storage.where(id: [ parent.id, child.id ]).count).to eq(2)
  end

  it 'still deletes a storage together with its empty children' do
    parent = create(:storage)
    create(:storage, parent: parent)

    destroy "/api/storages/#{parent.id}"

    expect(response).to have_http_status(204)
    expect(Storage.count).to eq(0)
  end
end
