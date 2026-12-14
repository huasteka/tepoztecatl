require 'rails_helper'

RSpec.describe MeasureUnit, type: :model do
  # Validation tests
  it { should validate_presence_of(:name) }
  it { should validate_presence_of(:acronym) }

  describe 'uniqueness' do
    # The matcher saves its subject, so it must satisfy the NOT NULL columns
    subject { build(:measure_unit) }

    it { should validate_uniqueness_of(:acronym) }
  end
end
