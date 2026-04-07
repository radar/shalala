# frozen_string_literal: true

ENV["RAILS_ENV"] ||= "test"

require "rails"
require "action_controller/railtie"
require "rspec/rails"
require "shalala"

class TestApp < Rails::Application
  config.root = File.expand_path("..", __dir__)
  config.eager_load = false
  config.secret_key_base = "test"
  config.hosts << "www.example.com"
  config.paths["config/routes.rb"] = File.expand_path("support/routes.rb", __dir__)
end

Rails.application.initialize!

RSpec.configure do |config|
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!
end
