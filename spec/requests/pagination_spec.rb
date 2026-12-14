require 'rails_helper'

RSpec.describe 'Pagination limits', type: :request do
  let(:user_id) { 1 }
  let(:headers) { valid_headers }

  before { create_list(:measure_unit, 101) }

  def page(params)
    get '/api/measure_units', params: params, headers: headers
    expect(response).to have_http_status(200)
    [ json['data'].size, json['meta']['pagination'].values_at('current_page', 'total_pages') ]
  end

  it 'caps the page size at 100' do
    expect(page(page_size: 100_000)).to eq([ 100, [ 1, 2 ] ])
  end

  it 'raises a page size below 1 to 1' do
    expect(page(page_size: 0)).to eq([ 1, [ 1, 101 ] ])
  end

  it 'falls back to the default page size when it is not a number' do
    expect(page(page_size: 'many')).to eq([ 10, [ 1, 11 ] ])
  end

  [ '0', '-3', 'abc', '1.5' ].each do |current_page|
    it "reads current_page=#{current_page} as the first page" do
      expect(page(current_page: current_page)).to eq([ 10, [ 1, 11 ] ])
    end
  end

  it 'answers an empty page for an absurdly large page number' do
    expect(page(current_page: '9' * 30).first).to eq(0)
  end

  it 'ignores a page parameter that is not a scalar' do
    expect(page(page_size: [ 5 ])).to eq([ 10, [ 1, 11 ] ])
  end
end
