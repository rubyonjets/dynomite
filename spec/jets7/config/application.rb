module Orders
  class Application < Jets::Application
    config.load_defaults 7.0
    config.eager_load = false
    config.project_name = "orders"
  end
end
