# frozen_string_literal: true

module ActionPrompt
  module Adapters
    # A test adapter that captures deliveries in memory without making real
    # API calls. Use this in your test suite to assert on prompt content.
    #
    # == Setup (spec/support/action_prompt.rb)
    #
    #   RSpec.configure do |config|
    #     config.before(:each) do
    #       ActionPrompt.reset_configuration!
    #       ActionPrompt::Adapters::Test.clear_deliveries!
    #     end
    #   end
    #
    # == Asserting on deliveries
    #
    #   it "sends the article body in the prompt" do
    #     ArticleSummarizerPrompt.summarize(article).deliver_now
    #
    #     delivery = ActionPrompt::Adapters::Test.deliveries.last
    #     expect(delivery[:prompt]).to include(article.body)
    #     expect(delivery[:options][:model]).to eq("gpt-4o-mini")
    #   end
    class Test < Base
      class << self
        # All prompts delivered since the last {clear_deliveries!} call.
        #
        # Each entry is a Hash with keys:
        #   - +:prompt+  — the rendered prompt string
        #   - +:options+ — the merged LLM options hash
        #
        # @return [Array<Hash>]
        def deliveries
          @deliveries ||= []
        end

        # Clears all recorded deliveries. Call this in a +before(:each)+ block.
        # @return [void]
        def clear_deliveries!
          @deliveries = []
        end
      end

      # Records the delivery and returns a predictable canned response string.
      #
      # @param prompt_text [String]
      # @param options [Hash]
      # @return [String]
      def complete(prompt_text, options = {})
        delivery = { prompt: prompt_text, options: options }
        self.class.deliveries << delivery
        "[ActionPrompt::Test] Response for #{options[:model] || "unknown-model"} " \
          "(#{prompt_text.length} chars)"
      end
    end
  end
end
