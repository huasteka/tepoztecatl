require 'rails_helper'

RSpec.describe 'Authentication', type: :request do
  let(:user_id) { 1 }

  def get_items(authorization)
    get '/api/items', headers: { 'Authorization' => authorization }
  end

  it 'accepts a bearer token' do
    get_items("Bearer #{token_generator(user_id)}")

    expect(response).to have_http_status(200)
  end

  it 'rejects a malformed token with 401' do
    get_items('garbage')

    expect(response).to have_http_status(401)
  end

  it 'rejects a token signed with another secret with 401' do
    get_items(JWT.encode({ user_id: user_id }, 'a-different-secret-of-at-least-32-bytes', 'HS256'))

    expect(response).to have_http_status(401)
  end

  it 'accepts a token signed by Zacatzontli with the shared default secret' do
    secret = '89c6d2bb0ca4c2e41d990ba4650409fe881c797b172' \
             'db8712e5a3b8a0f3413ce3a1ce790f98e0aa88b8e45' \
             '83db6e12803f3a2b77908fb4a8e28c3e3316b125f0'
    get_items("Bearer #{JWT.encode({ user_id: user_id }, secret, 'HS256')}")

    expect(response).to have_http_status(200)
  end
end
