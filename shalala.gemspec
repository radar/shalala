# frozen_string_literal: true

$LOAD_PATH.push File.expand_path('lib', __dir__)
require 'shalala/version'

Gem::Specification.new do |spec|
  spec.name = "shalala"
  spec.version = Shalala::VERSION
  spec.authors = ["Ryan Bigg"]
  spec.email = ["ryan@example.com"]

  spec.summary = "Rails engine exposing current git commit"
  spec.description = "Mounts /commit and returns a git commit SHA based on environment rules."
  spec.homepage = "https://github.com/radar/shalala"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.files = Dir[
    "app/**/*",
    "config/**/*",
    "lib/**/*",
    "*.md",
    "*.gemspec",
    "Rakefile"
  ]

  spec.add_dependency "rails", ">= 7.0"

  spec.add_development_dependency "rspec-rails", ">= 6.0"
end
