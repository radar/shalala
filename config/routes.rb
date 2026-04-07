# frozen_string_literal: true

Shalala::Engine.routes.draw do
  root to: "commits#show"
end
