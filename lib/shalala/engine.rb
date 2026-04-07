# frozen_string_literal: true

module Shalala
  class Engine < ::Rails::Engine
    isolate_namespace Shalala

    initializer "shalala.mount_route" do |app|
      app.config.to_prepare do
        next if app.routes.named_routes.key?(:shalala)

        app.routes.append do
          mount Shalala::Engine, at: "/commit", as: :shalala
        end
      end
    end
  end
end
