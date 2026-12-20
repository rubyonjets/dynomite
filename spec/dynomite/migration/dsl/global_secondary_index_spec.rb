describe Dynomite::Migration::Dsl::Index::Gsi do
  it "derives the name and projection for a partition-only index" do
    index = described_class.new(:create, partition_key: :post_id)
    expect(index.params).to eq(
      index_name: "post_id-index",
      key_schema: [{attribute_name: "post_id", key_type: "HASH"}],
      projection: {projection_type: "ALL"}
    )
  end

  it "builds a typed composite index with provisioned capacity" do
    index = described_class.new(:create, partition_key: :post_id, sort_key: "created_at:number", provisioned_throughput: 8)
    expect(index.params).to eq(
      index_name: "post_id-created_at-index",
      key_schema: [
        {attribute_name: "post_id", key_type: "HASH"},
        {attribute_name: "created_at", key_type: "RANGE"}
      ],
      projection: {projection_type: "ALL"},
      provisioned_throughput: {read_capacity_units: 8, write_capacity_units: 8}
    )
    expect(index.attribute_definitions).to eq([
      {attribute_name: "post_id", attribute_type: "S"},
      {attribute_name: "created_at", attribute_type: "N"}
    ])
  end
end
