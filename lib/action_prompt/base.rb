# frozen_string_literal: true

module ActionPrompt
  # Base class for all prompt classes. Subclass this to define your prompts.
  #
  # Each public instance method in a subclass is a "prompt action". Calling
  # the method at the class level returns an {ActionPrompt::Message} that can
  # be delivered synchronously via {ActionPrompt::Message#deliver_now}.
  #
  # == Defining a prompt
  #
  #   class ArticleSummarizerPrompt < ActionPrompt::Base
  #     # Class-level defaults override the global config for this class only.
  #     default model: "gpt-4o-mini", temperature: 0.5
  #
  #     def summarize(article)
  #       @article = article          # available in the ERB template as @article
  #       @word_limit = 150
  #
  #       prompt(model: "gpt-4o")     # optional per-action override
  #     end
  #   end
  #
  # == Delivering a prompt
  #
  #   response = ArticleSummarizerPrompt.summarize(article).deliver_now
  #
  # == Template location
  #
  #   app/views/action_prompts/article_summarizer_prompt/summarize.text.erb
  #
  class Base
    # Inheritable hash of default LLM options for the class.
    # Set via the {.default} class macro.
    class_attribute :default_options, default: {}, instance_accessor: false

    # ActionView path set populated by the Railtie (or set manually in tests).
    class_attribute :view_paths, default: ActionView::PathSet.new, instance_accessor: false

    class << self
      # Sets default LLM options for all actions within this class.
      # Options merge with the global config, and can be further overridden
      # per-action by passing options to {#prompt}.
      #
      # @param options [Hash] e.g. +model: "gpt-4o", temperature: 0.7+
      # @return [void]
      #
      # @example
      #   class MyPrompt < ActionPrompt::Base
      #     default model: "gpt-4o", temperature: 0.3
      #   end
      def default(**options)
        self.default_options = default_options.merge(options)
      end

      # Intercepts calls to public instance methods (prompt actions) and
      # returns an {ActionPrompt::Message}. This is the primary entry point
      # for building a prompt from outside the class.
      #
      # @example
      #   ArticleSummarizerPrompt.summarize(article)  # => ActionPrompt::Message
      #
      # @return [ActionPrompt::Message]
      def method_missing(method_name, *args, &block)
        if public_method_defined?(method_name)
          instance = new
          instance.send(:process, method_name, *args, &block)
          instance.message
        else
          super
        end
      end

      def respond_to_missing?(method_name, include_private = false)
        public_method_defined?(method_name) || super
      end
    end

    # The {ActionPrompt::Message} built by the most recent call to {#prompt}.
    # @return [ActionPrompt::Message, nil]
    attr_reader :message

    # Declares per-action LLM options and finalises the {Message} for this
    # action. Call this at the end of every action method.
    #
    # Options are merged in increasing priority order:
    #   global config defaults < class-level defaults < per-action options
    #
    # @param options [Hash] per-action overrides (e.g. +model:+, +temperature:+)
    # @return [ActionPrompt::Message]
    def prompt(options = {})
      merged_options = ActionPrompt.configuration.default_options
                                   .merge(self.class.default_options)
                                   .merge(options)
      @message = Message.new(self, @_action_name, merged_options)
    end

    private

    # Runs an action method by name and ensures a {Message} is available.
    #
    # @param method_name [Symbol, String]
    # @param args [Array]
    # @return [ActionPrompt::Message]
    def process(method_name, *args)
      @_action_name = method_name.to_s
      @message = nil
      public_send(method_name, *args)

      # Guard: if the developer forgot to call `prompt` in their action,
      # build a message with default options so deliver_now still works.
      @message ||= Message.new(self, @_action_name,
                               ActionPrompt.configuration.default_options
                                           .merge(self.class.default_options))
    end
  end
end
