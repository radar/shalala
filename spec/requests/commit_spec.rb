# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Commit endpoint", type: :request do
  around do |example|
    original_commit = ENV["GIT_COMMIT"]
    original_branch = ENV["GIT_BRANCH"]
    example.run
    ENV["GIT_COMMIT"] = original_commit
    ENV["GIT_BRANCH"] = original_branch
  end

  it "is mounted at /commit" do
    ENV["GIT_COMMIT"] = "deadbeef"
    ENV["GIT_BRANCH"] = "main"
    allow_any_instance_of(Shalala::CommitsController)
      .to receive(:development_environment?)
      .and_return(false)

    get "/commit"

    expect(response).to have_http_status(:ok)
    expect(response.body).to eq("commit: deadbeef\nbranch: main")
  end

  it "returns GIT_COMMIT in non-development environments" do
    ENV["GIT_COMMIT"] = "cafebabe"
    ENV["GIT_BRANCH"] = "release/1.2.3"
    allow_any_instance_of(Shalala::CommitsController)
      .to receive(:development_environment?)
      .and_return(false)

    get "/commit"

    expect(response).to have_http_status(:ok)
    expect(response.body).to eq("commit: cafebabe\nbranch: release/1.2.3")
  end

  it "returns not found when GIT_COMMIT is unset outside development" do
    ENV.delete("GIT_COMMIT")
    ENV.delete("GIT_BRANCH")
    allow_any_instance_of(Shalala::CommitsController)
      .to receive(:development_environment?)
      .and_return(false)

    get "/commit"

    expect(response).to have_http_status(:not_found)
  end

  it "returns GIT_COMMIT in development when set" do
    ENV["GIT_COMMIT"] = "beadfeed"
    ENV["GIT_BRANCH"] = "feature/shiny"
    allow_any_instance_of(Shalala::CommitsController)
      .to receive(:development_environment?)
      .and_return(true)

    get "/commit"

    expect(response).to have_http_status(:ok)
    expect(response.body).to eq("commit: beadfeed\nbranch: feature/shiny")
  end

  it "returns current git commit in development when GIT_COMMIT is unset" do
    ENV.delete("GIT_COMMIT")
    ENV.delete("GIT_BRANCH")
    allow_any_instance_of(Shalala::CommitsController)
      .to receive(:development_environment?)
      .and_return(true)
    allow_any_instance_of(Shalala::CommitsController)
      .to receive(:current_git_commit)
      .and_return("123abc")
    allow_any_instance_of(Shalala::CommitsController)
      .to receive(:current_git_branch)
      .and_return("main")

    get "/commit"

    expect(response).to have_http_status(:ok)
    expect(response.body).to eq("commit: 123abc\nbranch: main")
  end
end
