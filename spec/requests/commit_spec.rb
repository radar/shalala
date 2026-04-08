# frozen_string_literal: true

require "spec_helper"
require "rack/test"
require "shalala"

RSpec.describe "Commit endpoint" do
  include Rack::Test::Methods

  def app
    Shalala::App.new
  end

  around do |example|
    original_commit = ENV["GIT_COMMIT"]
    original_branch = ENV["GIT_BRANCH"]
    original_rack_env = ENV["RACK_ENV"]
    example.run
    ENV["GIT_COMMIT"] = original_commit
    ENV["GIT_BRANCH"] = original_branch
    ENV["RACK_ENV"] = original_rack_env
  end

  it "is accessible at its mounted path" do
    ENV["GIT_COMMIT"] = "deadbeef"
    ENV["GIT_BRANCH"] = "main"
    ENV["RACK_ENV"] = "production"

    get "/"

    expect(last_response.status).to eq(200)
    expect(last_response.body).to eq("commit: deadbeef\nbranch: main")
  end

  it "returns GIT_COMMIT in non-development environments" do
    ENV["GIT_COMMIT"] = "cafebabe"
    ENV["GIT_BRANCH"] = "release/1.2.3"
    ENV["RACK_ENV"] = "production"

    get "/"

    expect(last_response.status).to eq(200)
    expect(last_response.body).to eq("commit: cafebabe\nbranch: release/1.2.3")
  end

  it "returns not found when GIT_COMMIT is unset outside development" do
    ENV.delete("GIT_COMMIT")
    ENV.delete("GIT_BRANCH")
    ENV["RACK_ENV"] = "production"

    get "/"

    expect(last_response.status).to eq(404)
  end

  it "returns GIT_COMMIT in development when set" do
    ENV["GIT_COMMIT"] = "beadfeed"
    ENV["GIT_BRANCH"] = "feature/shiny"
    ENV["RACK_ENV"] = "development"

    get "/"

    expect(last_response.status).to eq(200)
    expect(last_response.body).to eq("commit: beadfeed\nbranch: feature/shiny")
  end

  it "returns current git commit in development when GIT_COMMIT is unset" do
    ENV.delete("GIT_COMMIT")
    ENV.delete("GIT_BRANCH")
    ENV["RACK_ENV"] = "development"
    allow_any_instance_of(Shalala::App)
      .to receive(:current_git_commit)
      .and_return("123abc")
    allow_any_instance_of(Shalala::App)
      .to receive(:current_git_branch)
      .and_return("main")

    get "/"

    expect(last_response.status).to eq(200)
    expect(last_response.body).to eq("commit: 123abc\nbranch: main")
  end
end
