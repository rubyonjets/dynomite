class CreateCommentsMigration < Dynomite::Migration
  def up
    create_table :comments do |t|
      t.partition_key "post_id:string" # required
      t.sort_key  "created_at:string" # optional
      t.provisioned_throughput(5) # sets both read and write, defaults to 5 when not set
    end
  end
end

describe Dynomite::Migration do
  context "mocked client" do
    let(:null) { double(:null).as_null_object }

    it "executes the migration" do
      migration = CreateCommentsMigration.new
      allow(migration).to receive(:create_table).and_return(null)
      allow(migration).to receive(:waiter).and_return(null)

      migration.up

      expect(migration).to have_received(:create_table)
    end
  end
end
