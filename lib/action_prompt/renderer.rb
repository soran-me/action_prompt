# frozen_string_literal: true

module ActionPrompt
  # Handles ERB template rendering for prompt actions via ActionView.
  #
  # Templates are resolved from the view paths configured on the prompt class
  # (defaults to +app/views/+ in a Rails app). The lookup path convention is:
  #
  #   app/views/action_prompts/<prompt_class_name>/<action_name>.text.erb
  #
  # == Examples
  #
  #   ArticleSummarizerPrompt  ->  action_prompts/article_summarizer_prompt/summarize.text.erb
  #   Admin::ReportPrompt      ->  action_prompts/admin/report_prompt/generate.text.erb
  class Renderer
    # @param prompt_instance [ActionPrompt::Base] owns the instance variables for the template
    # @param action_name [String] the prompt action method name
    def initialize(prompt_instance, action_name)
      @prompt_instance = prompt_instance
      @action_name = action_name
    end

    # Renders the ERB template and returns the resulting string.
    #
    # @return [String] the rendered prompt body
    # @raise [ActionView::MissingTemplate] if the template file cannot be found
    def render
      lookup_context = ActionView::LookupContext.new(resolved_view_paths)
      view = ActionView::Base.with_empty_template_cache.new(lookup_context, assigns, nil)
      view.render(template: template_path, formats: [:text], handlers: [:erb])
    end

    private

    # Derives the template path from the prompt class name and action.
    #
    # @return [String] e.g. "action_prompts/article_summarizer_prompt/summarize"
    def template_path
      class_segment = @prompt_instance.class.name
                                      .gsub("::", "/")
                                      .gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2')
                                      .gsub(/([a-z\d])([A-Z])/, '\1_\2')
                                      .downcase

      "action_prompts/#{class_segment}/#{@action_name}"
    end

    # Returns the view paths configured on the prompt class, falling back to
    # the Rails app root or the current working directory.
    #
    # @return [Array<String>]
    def resolved_view_paths
      class_paths = @prompt_instance.class.view_paths.to_a.map(&:to_s)
      return class_paths unless class_paths.empty?

      if defined?(Rails) && Rails.respond_to?(:root) && Rails.root
        [Rails.root.join("app", "views").to_s]
      else
        [File.expand_path("app/views", Dir.pwd)]
      end
    end

    # Collects public instance variables from the prompt, exposing them
    # to the ERB template as top-level assigns.
    #
    # Variables prefixed with +_+ or named +message+ are excluded.
    #
    # @return [Hash{String => Object}]
    def assigns
      @prompt_instance.instance_variables.each_with_object({}) do |ivar, hash|
        name = ivar.to_s.delete_prefix("@")
        next if name.start_with?("_") || name == "message"

        hash[name] = @prompt_instance.instance_variable_get(ivar)
      end
    end
  end
end
