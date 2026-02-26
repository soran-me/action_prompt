# frozen_string_literal: true

require "active_support"
require "active_support/core_ext/class/attribute"
require "active_support/core_ext/string/inflections"
require "action_view"

require_relative "action_prompt/version"
require_relative "action_prompt/adapters/base"
require_relative "action_prompt/adapters/null"
require_relative "action_prompt/adapters/test"
require_relative "action_prompt/configuration"
require_relative "action_prompt/renderer"
require_relative "action_prompt/message"
require_relative "action_prompt/base"

# ActionPrompt is an ActionMailer-inspired framework for defining, rendering,
# and delivering LLM prompts in Ruby on Rails applications.
#
# == Configuration
#
#   ActionPrompt.configure do |config|
#     config.adapter = MyAdapter.new(api_key: ENV.fetch("MY_API_KEY"))
#     config.default_options = { model: "gpt-4o", temperature: 0.7 }
#   end
#
# == Delivery
#
#   response = ArticleSummarizerPrompt.summarize(article).deliver_now
#
module ActionPrompt
  class << self
    # Returns the global configuration object.
    # @return [ActionPrompt::Configuration]
    def configuration
      @configuration ||= Configuration.new
    end

    # Yields the {Configuration} for block-style setup.
    # @yieldparam config [ActionPrompt::Configuration]
    # @return [void]
    def configure
      yield configuration
    end

    # Resets configuration to defaults. Primarily useful in test suites.
    # @return [void]
    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end

require_relative "action_prompt/railtie" if defined?(Rails::Railtie)
