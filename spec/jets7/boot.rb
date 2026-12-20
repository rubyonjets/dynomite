ENV["JETS_ENV"] = "test"
ENV["JETS_PREVIEW"] = "pr-42"
ENV["AWS_EC2_METADATA_DISABLED"] = "true"
require "jets"

abort "Expected Jets 7" unless Jets::VERSION.start_with?("7.")
def Jets.project_namespace
  raise "Dynomite must use Jets.stack on Jets 7"
end

Jets.boot
abort "Wrong stack" unless Jets.stack == "orders-test-pr-42"
abort "Wrong DynamoDB namespace" unless Dynomite.config.namespace == Jets.stack
puts "Jets #{Jets::VERSION} loaded Dynomite #{Dynomite::VERSION} with #{Jets.stack}"
