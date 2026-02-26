# frozen_string_literal: true

module ActionPrompt
  # Holds global configuration for the ActionPrompt framework.
  #
  # Configure via an initializer:
  #
  #   # config/initializers/action_prompt.rb
  #   ActionPrompt.configure do |config|
  #     config.adapter = MyOpenAIAdapter.new(api_key: ENV.fetch("OPENAI_API_KEY"))
  #     config.default_options = { model: "gpt-4o", temperature: 0.7 }
  #   end
  class Configuration
    # The active delivery adapter. Defaults to the Test adapter.
    # @return [ActionPrompt::Adapters::Base]
    attr_accessor :adapter

    # Global default options passed to every adapter call unless overridden.
    # @return [Hash]
    attr_accessor :default_options

    # Logger instance. Defaults to Rails.logger inside a Rails app.
    # @return [Logger]
    attr_accessor :logger

    def initialize
      @adapter = ActionPrompt::Adapters::Test.new
      @default_options = {}
      @logger = default_logger
    end

    private

    def default_logger
      defined?(Rails) ? Rails.logger : Logger.new($stdout, level: Logger::INFO)
    end
  end
end
