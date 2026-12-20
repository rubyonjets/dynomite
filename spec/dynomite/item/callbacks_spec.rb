class CallbacksTester < Dynomite::Item
  field :title
  attr_reader :events

  after_initialize { @events = [:initialize] }
  before_create { events << :create }
  before_save { events << :save }
  before_update { events << :update }
  before_destroy { events << :destroy }
end

describe CallbacksTester, tables: {callbacks_testers: ->(t) { t.partition_key :id }} do
  it "runs the callbacks for each stage of the same record" do
    model = described_class.new
    expect(model.events).to eq([:initialize])

    model.save!
    expect(model.events).to eq([:initialize, :save, :create])

    model.events.clear
    model.update!(title: "updated")
    expect(model.events).to eq([:save, :update])

    model.events.clear
    model.destroy
    expect(model.events).to eq([:destroy])
  end
end
