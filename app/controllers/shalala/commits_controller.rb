# frozen_string_literal: true

module Shalala
  class CommitsController < ActionController::Base
    def show
      commit = resolved_commit
      branch = resolved_branch

      if commit.present?
        render plain: "commit: #{commit}\nbranch: #{branch}"
      else
        head :not_found
      end
    end

    private

    def resolved_commit
      env_commit = ENV["GIT_COMMIT"]
      return env_commit if env_commit.present?
      return current_git_commit if development_environment?

      nil
    end

    def resolved_branch
      env_branch = ENV["GIT_BRANCH"]
      return env_branch if env_branch.present?

      current_git_branch
    end

    def development_environment?
      Rails.env.development?
    end

    def current_git_commit
      Dir.chdir(Rails.root) do
        sha = `git rev-parse HEAD`.strip
        $?.success? ? sha : nil
      end
    rescue StandardError
      nil
    end

    def current_git_branch
      Dir.chdir(Rails.root) do
        branch = `git branch --show-current`.strip
        return branch if $?.success? && branch.present?

        fallback_branch = `git rev-parse --abbrev-ref HEAD`.strip
        $?.success? ? fallback_branch : nil
      end
    rescue StandardError
      nil
    end
  end
end
