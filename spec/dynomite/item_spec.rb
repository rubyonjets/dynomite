class Post < Dynomite::Item
  fields :title, :desc
end

class Comment < Dynomite::Item
  fields :post_id, :timestamp, :title
end

module Ns
  class Pet < Dynomite::Item
  end
end

class LockedPost < Dynomite::Item
  field :title
  enable_locking
end

class ValidatedItem < Dynomite::Item
  fields :field1, :field2
  validates :field1, presence: true
end

describe Dynomite::Item, tables: {
  locked_posts: ->(t) { t.partition_key :id },
  posts: ->(t) { t.partition_key :id },
  comments: ->(t) { t.partition_key :post_id; t.sort_key "timestamp:number" },
  validated_items: ->(t) { t.partition_key :id }
} do
  it "namespaces plural table names, including nested models" do
    namespace = Dynomite.config.namespace
    expect(Post.table_name).to eq("#{namespace}_posts")
    expect(Comment.table_name).to eq("#{namespace}_comments")
    expect(Ns::Pet.table_name).to eq("#{namespace}_ns_pets")
  end

  it "discovers partition and sort keys from the table" do
    expect(Post.partition_key_field).to eq("id")
    expect(Post.sort_key_field).to be_nil
    expect(Comment.partition_key_field).to eq("post_id")
    expect(Comment.sort_key_field).to eq("timestamp")
  end

  it "exposes declared fields through attributes and dot notation" do
    post = Post.new(desc: "text")
    expect(post.title).to be_nil
    expect(post.attrs).to eq("desc" => "text")
    post.title = "first"
    expect(post.attrs[:title]).to eq("first")
    post.attributes = {title: "second"}
    expect(post.title).to eq("second")
  end

  it "requires a declaration for dot notation on extra attributes" do
    post = Post.new(extra: "value")
    expect(post[:extra]).to eq("value")
    expect { post.extra }.to raise_error(NoMethodError)
  end

  it "generates an ID, finds by ID or hash, and reloads changes" do
    post = Post.new(title: "first")
    post.save!
    expect(post).not_to be_new_record
    expect(post.created_at).not_to be_nil
    expect(post.updated_at).not_to be_nil
    expect(post.id).to match(/\Apost-[a-zA-Z0-9]{16}\z/)
    expect(Post.find(post.id).title).to eq("first")
    Post.find(id: post.id).update!(title: "second")
    post.reload
    expect(post.title).to eq("second")
  end

  it "reloads using both parts of the key" do
    comment = Comment.new(post_id: "one", timestamp: 12345, title: "first")
    comment.save!
    expect { Comment.new(post_id: "one", timestamp: 12345).save! }
      .to raise_error(Dynomite::Error::RecordNotUnique)
    Comment.find(post_id: "one", timestamp: 12345).update!(title: "second")
    comment.reload
    expect(comment.title).to eq("second")
  end

  it "distinguishes a stale update from a duplicate insert" do
    post = LockedPost.new(title: "first")
    post.save!
    stale = LockedPost.find(post.id)
    post.title = "second"
    post.save!
    stale.title = "stale"
    expect { stale.save! }.to raise_error(Dynomite::Error::StaleObject)
    expect(LockedPost.find(post.id).title).to eq("second")
  end

  it "removes a single attribute without losing other fields" do
    post = Post.new(title: "title", desc: "old")
    post.save!
    post.delete_attribute(:desc)
    saved = Post.find(post.id)
    expect(saved.attrs).not_to have_key("desc")
    expect(saved.title).to eq("title")
  end

  it "scans, counts and deletes a persisted item" do
    count = Post.count
    post = Post.new(title: "delete me")
    post.save!
    expect(Post.scan.map(&:id)).to include(post.id)
    expect(Post.count).to eq(count + 1)
    post.delete
    expect(Post.scan.map(&:id)).not_to include(post.id)
    expect(Post.count).to eq(count)
  end

  it "validates only the required fields and saves after correction" do
    item = ValidatedItem.new
    expect(item.save).to equal(item)
    expect(item).to be_new_record
    expect(item.errors[:field1]).to eq(["can't be blank"])
    expect(item.errors[:field2]).to be_empty
    item.field1 = "content"
    item.save
    expect(item.errors).to be_empty
    expect(ValidatedItem.find(item.id).field1).to eq("content")
  end

  it "raises on invalid save! and persists valid data" do
    item = ValidatedItem.new
    expect { item.save! }.to raise_error(Dynomite::Error::Validation)
    expect(item.errors[:field1]).not_to be_empty
    item.field1 = "content"
    item.save!
    expect(item).not_to be_new_record
  end
end
