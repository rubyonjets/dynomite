describe Dynomite::Migration::Dsl do
  # Supports this DSL, the `t` variable passed to the block is the Dsl instance
  #
  # class CreateCommentsMigration < Dynomite::Migration
  #   def up
  #     create_table :comments do |t|
  #       t.partition_key "post_id:string" # required
  #       t.sort_key  "created_at:string" # optional
  #       t.provisioned_throughput(5) # sets both read and write, defaults to 5 when not set
  #     end
  #   end
  # end
  context "create_table" do
    let(:dsl) do
      dsl = Dynomite::Migration::Dsl.new(:create_table, "posts")
      allow(dsl).to receive(:client).and_return(double(:client).as_null_object)
      dsl
    end

    it "build up the dsl in memory" do
      dsl.partition_key "id:string" # required
      dsl.sort_key  "created_at:string" # optional
      dsl.provisioned_throughput(25)

      expect(dsl.key_schema).to eq([
        {:attribute_name=>"id", :key_type=>"HASH"},
        {:attribute_name=>"created_at", :key_type=>"RANGE"}])
      expect(dsl.attribute_definitions).to eq([
        {:attribute_name=>"id", :attribute_type=>"S"},
        {:attribute_name=>"created_at", :attribute_type=>"S"}])
      expect(dsl.provisioned_throughput).to eq(
        :read_capacity_units=>25,
        :write_capacity_units=>25
      )
    end
  end

  context "update_table" do
    let(:dsl) do
      Dynomite::Migration::Dsl.new(:update_table, "comments")
    end

    it "builds up the gsi index params" do
      dsl.provisioned_throughput(18)
      allow(dsl).to receive(:desc_table).and_return(double(attribute_definitions: []))
      dsl.add_gsi(partition_key: :post_id, sort_key: :updated_at)
      dsl.update_gsi(index_name: "another-index", provisioned_throughput: 8)
      dsl.remove_gsi(index_name: "old-index")

      params = dsl.params
      expect(params[:attribute_definitions].map { |a| a[:attribute_name] }).to eq(%w[post_id updated_at])
      expect(params[:global_secondary_index_updates]).to match([
        {create: include(index_name: "post_id-updated_at-index")},
        {update: {index_name: "another-index", provisioned_throughput: {read_capacity_units: 8, write_capacity_units: 8}}},
        {delete: {index_name: "old-index"}}
      ])
    end
  end
end
