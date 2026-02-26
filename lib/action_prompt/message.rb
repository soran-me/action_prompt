# frozen_string_literal: true

module ActionPrompt
  # Represents a fully prepared prompt ready for delivery to an LLM adapter.
  # Analogous to +Mail::Message+ in ActionMailer.
  #
  # Instances are returned by calling a class-level action method:
  #
  #   message = ArticleSummarizerPrompt.summarize(article)
  #   message.body       # => rendered ERB string (lazily evaluated)
  #   message.deliver_now  # => LLM response string
  class Message
    # The prompt instance that built this message.
    # @return [ActionPrompt::Base]
    attr_reader :prompt_instance

    # The name of the action that built this message.
    # @return [String]
    attr_reader :action_name

    # Merged LLM options (global defaults < class defaults < per-action options).
    # @return [Hash]
    attr_reader :options

    # @param prompt_instance [ActionPrompt::Base]
    # @param action_name [String]
    # @param options [Hash]
    def initialize(prompt_instance, action_name, options = {})
      @prompt_instance = prompt_instance
      @action_name = action_name
      @options = options
    end

    # The rendered prompt body. Evaluated lazily on first access.
    #
    # @return [String]
    def body
      @body ||= Renderer.new(prompt_instance, action_name).render
    end

    # Delivers the prompt to the configured adapter synchronously and returns
    # the LLM response.
    #
    # @return [String, nil] the LLM's response (type depends on the adapter)
    def deliver_now
      log_delivery
      ActionPrompt.configuration.adapter.complete(body, options)
    end

    # Enqueues the prompt for asynchronous delivery via ActiveJob.
    #
    # @note Full ActiveJob integration is planned for a future release.
    #   This currently raises +NotImplementedError+.
    # @raise [NotImplementedError]
    def deliver_later(**_kwargs)
      raise NotImplementedError,
            "deliver_later is not yet implemented. Use deliver_now. " \
            "ActiveJob integration is planned for a future release."
    end

    # @return [String]
    def inspect
      "#<ActionPrompt::Message action=#{action_name.inspect} options=#{options.inspect}>"
    end

    alias to_s inspect

    private

    def log_delivery
      logger = ActionPrompt.configuration.logger
      return unless logger

      logger.debug do
        "[ActionPrompt] Delivering #{prompt_instance.class.name}##{action_name} " \
          "via #{ActionPrompt.configuration.adapter.class.name} " \
          "with options #{options.inspect}"
      end
    end
  end
end
