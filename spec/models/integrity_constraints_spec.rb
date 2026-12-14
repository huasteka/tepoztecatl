require 'rails_helper'

RSpec.describe 'Database integrity constraints' do
  def save_without_validation(record)
    record.save!(validate: false)
  end

  it 'keeps storage codes unique' do
    create(:storage, code: 'dup')

    expect { save_without_validation(build(:storage, code: 'dup')) }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it 'keeps measure unit acronyms unique' do
    create(:measure_unit, acronym: 'dup')

    expect { save_without_validation(build(:measure_unit, acronym: 'dup')) }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it 'keeps item codes unique' do
    create(:item, code: 'dup')

    expect { save_without_validation(build(:item, code: 'dup')) }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it 'allows one stock per storage and item' do
    stock = create(:stock)

    expect { save_without_validation(build(:stock, storage: stock.storage, item: stock.item)) }
      .to raise_error(ActiveRecord::RecordNotUnique)
  end
end
