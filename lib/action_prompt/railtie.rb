# frozen_string_literal: true

require "rails/railtie"

module ActionPrompt
  class Railtie < Rails::Railtie
    # Ensure app/prompts is part of the autoload paths so prompt classes
    # are loaded by Zeitwerk without any extra configuration.
    initializer "action_prompt.add_autoload_paths" do |app|
      prompts_path = app.root.join("app", "prompts").to_s

      app.config.autoload_paths      << prompts_path
      app.config.eager_load_paths    << prompts_path
    end

    # Point ActionPrompt::Base's view paths at the application's view directory
    # so ERB templates resolve correctly from app/views/action_prompts/.
    initializer "action_prompt.configure_view_paths" do |app|
      ActiveSupport.on_load(:action_prompt) do
        ActionPrompt::Base.view_paths = ActionView::PathSet.new(
          [app.root.join("app", "views").to_s]
        )
      end
    end

    # Use Rails.logger once the app is fully initialized.
    initializer "action_prompt.set_logger" do
      ActiveSupport.on_load(:action_prompt) do
        ActionPrompt.configuration.logger = Rails.logger
      end
    end

    # Allow prompt classes to call run_load_hooks in the future.
    ActiveSupport.run_load_hooks(:action_prompt, Base)
  end
end
