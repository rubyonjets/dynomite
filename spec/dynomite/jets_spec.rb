require "open3"

describe "Jets integration" do
  # Each process loads Dynomite once, just as Bundler does during app boot.
  def run_with_jets(code)
    out, err, status = Open3.capture3(RbConfig.ruby, "-Ilib", "-e", code)
    expect(status).to be_success, err
    out.strip
  end

  it "loads without the engine on Jets 6" do
    expect(run_with_jets(<<~CODE)).to eq("ok")
      module Jets; end
      require "dynomite"
      puts "ok" if Dynomite.config
    CODE
  end

  [5, 7].each do |version|
    it "selects the stack namespace on Jets #{version}" do
      expect(run_with_jets(<<~CODE)).to eq("orders-dev")
        module Jets
          class Engine
            def self.config = self
            def self.after_initialize = yield
          end
          def self.env = self
          def self.production? = false
          def self.project_namespace
            raise "deprecated getter" if #{version} == 7
            "orders-dev"
          end
          def self.stack = "orders-dev" if #{version} == 7
        end
        require "dynomite"
        puts Dynomite.config.default_namespace
      CODE
    end
  end
end
