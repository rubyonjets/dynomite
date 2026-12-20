class QueryRelationTester < Dynomite::Item
  fields :category, :price
end

describe Dynomite::Item::Query::Relation, tables: {
  query_relation_testers: lambda do |t|
    t.partition_key :id
    t.add_gsi :category
  end
} do
  it "applies a filter after querying a secondary index" do
    QueryRelationTester.new(category: "books", price: 10).save!
    QueryRelationTester.new(category: "books", price: 30).save!
    QueryRelationTester.new(category: "games", price: 40).save!

    results = QueryRelationTester.where(category: "books").where("price.gt" => 20)
    expect(results.to_params[:index_name]).to eq("category-index")
    expect(results.map(&:price)).to eq([30])
  end
end
