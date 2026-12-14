require 'rails_helper'

# The UI sends JSON bodies and reads JSON:API responses
RSpec.describe 'Content negotiation', type: :request do
  let(:user_id) { 1 }

  [ 'application/json', 'application/vnd.api+json' ].each do |content_type|
    it "reads a #{content_type} request body and answers with JSON:API" do
      post '/api/measure_units',
           params: { name: 'Kilogram', acronym: 'kg' }.to_json,
           headers: { 'Authorization' => token_generator(user_id), 'Content-Type' => content_type }

      expect(response).to have_http_status(201)
      expect(response.media_type).to eq('application/vnd.api+json')
      expect(json['data']['attributes']).to eq('name' => 'Kilogram', 'acronym' => 'kg')
    end
  end
end
