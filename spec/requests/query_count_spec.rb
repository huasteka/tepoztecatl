require 'rails_helper'

RSpec.describe 'List endpoints', type: :request do
  let(:user_id) { 1 }
  let(:headers) { valid_headers }

  def queries_for(path)
    count_queries { get path, headers: headers }
  end

  it 'loads the operation history with a constant number of queries' do
    create(:operation, operation_type: :deposit)
    baseline = queries_for('/api/operations/stocks/history')
    create_list(:operation, 4, operation_type: :deposit)

    expect(queries_for('/api/operations/stocks/history')).to eq(baseline)
    expect(json['data'].size).to eq(5)
  end

  it 'loads the storage tree with a constant number of queries' do
    create(:storage, parent: create(:storage))
    baseline = queries_for('/api/storages')
    4.times { create(:storage, parent: create(:storage)) }

    expect(queries_for('/api/storages')).to eq(baseline)
    expect(json['data'].size).to eq(5)
  end
end
