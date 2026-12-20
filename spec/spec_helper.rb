require "securerandom"
ENV["DYNOMITE_TEST"] = '1'
ENV['DYNOMITE_ROOT'] = 'spec/fixtures/app_root'
ENV['DYNOMITE_ENV'] = 'test'
ENV['JETS_ROOT'] = 'spec/fixtures'
# Ensures aws api never called. Fixture home folder does not contain ~/.aws/credentials
ENV['HOME'] = File.join(Dir.pwd,'spec/fixtures/home')

require "byebug"
root = File.expand_path("../", File.dirname(__FILE__))
require "#{root}/lib/dynomite"

# Setting up dynamodb-local for specs for acceptance test
# Some tests will mock out aws-sdk API calls and some will use dynamodb-local
ENV['AWS_REGION'] = 'us-west-2'
ENV['AWS_SECRET_ACCESS_KEY'] = 'local'
ENV['AWS_ACCESS_KEY_ID'] = 'local'
Dynomite.configure do |config|
  config.endpoint = "http://localhost:8000"
  config.warn_on_scan = false
end

module Helper
  def execute(cmd)
    puts "Running: #{cmd}" if show_command?
    out = `#{cmd}`
    puts out if show_command?
    out
  end

  # Added SHOW_COMMAND because DEBUG is also used by other libraries like
  # bundler and it shows its internal debugging logging also.
  def show_command?
    ENV['DEBUG'] || ENV['SHOW_COMMAND']
  end
end

RSpec.configure do |c|
  c.include Helper
end

# Keep parallel runs isolated, even on a shared DynamoDB Local instance.
ENV["DYNOMITE_NAMESPACE"] = "spec_#{SecureRandom.hex(6)}"

RSpec.shared_context "local tables" do
  before(:context) do
    @created_tables = []
    self.class.metadata.fetch(:tables).each do |name, definition|
      params = Dynomite::Migration::Dsl.new(:create_table, name, &definition).params
      Dynomite::Item.client.create_table(params)
      @created_tables << params.fetch(:table_name)
    end
  end

  after(:context) do
    @created_tables.each { |name| Dynomite::Item.client.delete_table(table_name: name) }
  end
end

RSpec.configure do |config|
  config.include_context "local tables", :tables
end
