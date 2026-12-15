# Stands in for Redis: every user may do everything unless a spec says otherwise
RSpec.shared_context "permissions" do
  let(:permissions) do
    %w[storage item measure_unit stock].product(%w[create read update delete]).map { |object, action| "storage.#{object}.#{action}" }
  end

  before do
    allow_any_instance_of(PermissionStore).to receive(:read) { permissions && { permissions: permissions }.to_json }
  end
end

RSpec.configure { |config| config.include_context "permissions" }
