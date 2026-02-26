# frozen_string_literal: true

require_relative "lib/action_prompt/version"

Gem::Specification.new do |spec|
  spec.name = "action_prompter"
  spec.version = ActionPrompt::VERSION
  spec.authors = ["James Alain Dantes"]
  spec.email = ["112568643+jamesalaindantes94@users.noreply.github.com"]

  spec.summary = "Rails-native conventions for integrating Large Language Models."
  spec.description = <<~DESC
    ActionPrompt provides an ActionMailer-inspired DSL for defining, rendering, and
    delivering LLM prompts in Ruby on Rails applications. Write prompts as ERB
    templates, configure pluggable adapters, and deliver to any LLM provider.
  DESC

  spec.homepage = "https://github.com/soran-me/action_prompt"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.glob("{lib,app}/**/*", File::FNM_DOTMATCH)
                  .reject { |f| File.directory?(f) }
                  .concat(%w[README.md LICENSE.txt CHANGELOG.md])

  spec.require_paths = ["lib"]

  spec.add_dependency "railties", ">= 7.0"
  spec.add_dependency "actionview", ">= 7.0"
  spec.add_dependency "activesupport", ">= 7.0"
end
