require 'rails_helper'

RSpec.describe 'Nested storages', type: :request do
  let(:user_id) { 1 }
  let(:headers) { valid_headers }
  let(:parent) { create(:storage) }

  def add_child(parent_id, params)
    post "/api/storages/#{parent_id}/add", params: params, headers: headers
  end

  it 'creates a child storage' do
    add_child parent.id, { code: 'C-1', name: 'Child' }

    expect(response).to have_http_status(201)
    expect(parent.children.pluck(:code)).to eq([ 'C-1' ])
    expect(json['data']['attributes']['code']).to eq('C-1')
  end

  it 'rejects an invalid child' do
    add_child parent.id, { name: 'No code' }

    expect(response).to have_http_status(422)
    expect(json['errors'].pluck('title')).to eq([ 'Código não pode ficar em branco' ])
  end

  it 'answers 404 for an unknown parent' do
    add_child 0, { code: 'C-1', name: 'Child' }

    expect(response).to have_http_status(404)
  end
end
