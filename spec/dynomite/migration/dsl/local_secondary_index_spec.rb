describe Dynomite::Migration::Dsl::Index::Lsi do
  it "shares the table partition key and defines only the new sort key" do
    index = described_class.new("post_id", sort_key: "created_at:number")
    expect(index.params).to eq(
      index_name: "created_at-index",
      key_schema: [
        {attribute_name: "post_id", key_type: "HASH"},
        {attribute_name: "created_at", key_type: "RANGE"}
      ],
      projection: {projection_type: "ALL"}
    )
    expect(index.attribute_definitions).to eq([{attribute_name: "created_at", attribute_type: "N"}])
  end

  it "keeps a custom name and projection" do
    index = described_class.new("post_id", sort_key: :title, index_name: "by-title", projection: {projection_type: "KEYS_ONLY"})
    expect(index.params).to include(index_name: "by-title", projection: {projection_type: "KEYS_ONLY"})
  end
end
