class QueryParamsTester < Dynomite::Item
  fields :name, :email, :active, :age
end

describe Dynomite::Item::Query::Params, tables: {
  query_params_testers: lambda do |t|
    t.partition_key :id
    t.add_gsi :email
    t.add_gsi :name
  end
} do
  let(:model) { QueryParamsTester }

  it "combines chained filters without an index" do
    params = model.where(active: true).where(age: 30).to_params
    expect(params).to eq(
      table_name: model.table_name,
      expression_attribute_names: {"#active_0" => "active", "#age_1" => "age"},
      expression_attribute_values: {":active_0" => true, ":age_1" => 30},
      filter_expression: "#active_0 = :active_0 AND #age_1 = :age_1"
    )
  end

  it "separates indexed conditions from filters" do
    params = model.where(email: "test@example.com", active: true).to_params
    expect(params).to include(
      index_name: "email-index",
      key_condition_expression: "#email_0 = :email_0",
      filter_expression: "#active_1 = :active_1"
    )
  end

  it "prefers the primary key to a secondary index" do
    params = model.where(id: "abc", name: "Tung").to_params
    expect(params).to include(key_condition_expression: "#id_0 = :id_0", filter_expression: "#name_1 = :name_1")
    expect(params).not_to have_key(:index_name)
  end

  [true, false].each do |direction|
    it "preserves scan_index_forward=#{direction}" do
      params = model.where(name: "Tung").scan_index_forward(direction).to_params
      expect(params).to include(index_name: "name-index", scan_index_forward: direction)
    end
  end

  {"gt" => [30, "#age_0 > :age_0"], "in" => [[30, 35], "#age_0 in (:age_0_0, :age_0_1)"],
   "between" => [[30, 35], "#age_0 between :age_0_0 AND :age_0_1"]}.each do |operator, (value, expression)|
    it "builds the #{operator} filter" do
      params = model.where("age.#{operator}" => value).to_params
      expect(params[:filter_expression]).to eq(expression)
      expect(params[:expression_attribute_values].values).to eq(Array(value))
    end
  end

  it "builds a prefix filter" do
    params = model.all.begins_with("name", "Tu").to_params
    expect(params[:filter_expression]).to eq("begins_with(#name, :Tu)")
  end
end
