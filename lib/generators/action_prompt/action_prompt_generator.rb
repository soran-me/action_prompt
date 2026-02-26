# frozen_string_literal: true

require "rails/generators"
require "rails/generators/named_base"

module ActionPrompt
  # Rails generator that creates a prompt class and its ERB view templates.
  #
  # == Usage
  #
  #   rails generate action_prompt NAME [action action ...]
  #
  # == Examples
  #
  #   rails generate action_prompt ArticleSummarizer summarize
  #   rails generate action_prompt Moderation classify flag
  #   rails generate action_prompt Admin::Report generate
  #
  # Each invocation creates:
  #   * app/prompts/<name>_prompt.rb
  #   * app/views/action_prompts/<name>_prompt/<action>.text.erb  (one per action)
  class ActionPromptGenerator < Rails::Generators::NamedBase
    source_root File.expand_path("templates", __dir__)

    argument :actions,
             type: :array,
             default: [],
             banner: "action action ..."

    desc "Creates an ActionPrompt prompt class and ERB view template(s)."

    # ------------------------------------------------------------------ #
    # Steps
    # ------------------------------------------------------------------ #

    def create_prompt_file
      template "prompt.rb.tt",
               File.join("app/prompts", class_path, "#{file_name}_prompt.rb")
    end

    def create_view_files
      actions.each do |action|
        @current_action = action
        template "prompt.text.erb.tt",
                 File.join("app/views/action_prompts", class_path,
                           "#{file_name}_prompt", "#{action}.text.erb")
      end
    end

    private

    # Full CamelCase class name including the "Prompt" suffix.
    # @return [String] e.g. "ArticleSummarizerPrompt"
    def prompt_class_name
      "#{class_name}Prompt"
    end

    attr_reader :current_action
  end
end
