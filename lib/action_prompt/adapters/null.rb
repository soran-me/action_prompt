# frozen_string_literal: true

module ActionPrompt
  module Adapters
    # A no-op adapter that silently discards all prompts and returns +nil+.
    #
    # Useful for disabling LLM calls in environments where you want to
    # suppress all outbound requests (e.g., a staging environment without
    # API credentials).
    #
    #   ActionPrompt.configure do |config|
    #     config.adapter = ActionPrompt::Adapters::Null.new
    #   end
    class Null < Base
      # @return [nil] always returns nil without making any external calls
      def complete(prompt_text, options = {}) # rubocop:disable Lint/UnusedMethodArgument
        nil
      end
    end
  end
end
