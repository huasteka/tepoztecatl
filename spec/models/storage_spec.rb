require 'rails_helper'

RSpec.describe Storage, type: :model do
  # Association tests
  it { should have_many(:children) }
  it { should belong_to(:parent).optional }

  # Validation tests
  it { should validate_presence_of(:code) }
  it { should validate_presence_of(:name) }

  describe 'uniqueness' do
    # The matcher saves its subject, so it must satisfy the NOT NULL columns
    subject { build(:storage, code: 'CODE') }

    it { should validate_uniqueness_of(:code) }
  end
end
