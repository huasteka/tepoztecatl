require 'rails_helper'

RSpec.describe 'Permissions', type: :request do
  let(:headers) { { 'Authorization' => "Bearer #{token_generator(1)}" } }

  it "reads the session of the user in the token" do
    expect_any_instance_of(PermissionStore).to receive(:read).with("auth::1").and_return(nil)

    get '/api/items', headers: headers

    expect(response).to have_http_status(401)
  end

  context 'with read access to items only' do
    let(:permissions) { [ 'storage.item.read' ] }

    it 'allows what the permission covers' do
      get '/api/items', headers: headers

      expect(response).to have_http_status(200)
    end

    it 'forbids everything else' do
      requests = [
        [ :post, '/api/items' ], [ :get, '/api/storages' ], [ :post, '/api/storages/1/add' ],
        [ :delete, '/api/measure_units/1' ], [ :get, '/api/operations/stocks/history' ],
        [ :post, '/api/operations/stocks/deposit' ]
      ]
      requests.each do |method, path|
        send(method, path, headers: headers)

        expect(response).to have_http_status(403), "#{method} #{path}"
      end
    end
  end
end
