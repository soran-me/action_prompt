# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-02-26

### Added

- Published as `action_prompter` gem (`require "action_prompt"`, module `ActionPrompt`)
- `ActionPrompt::Base` with ActionMailer-inspired DSL for defining prompt actions
- ERB template rendering via ActionView (templates in `app/views/action_prompts/`)
- Pluggable adapter system (`ActionPrompt::Adapters::Base`)
- Built-in `Test` adapter for use in test suites (captures deliveries in memory)
- Built-in `Null` adapter for suppressing LLM calls in specific environments
- Global configuration via `ActionPrompt.configure`
- Per-class default options via `.default(model:, temperature:, ...)`
- `ActionPrompt::Message` with `deliver_now` for synchronous delivery
- Rails generator: `rails generate action_prompt NAME [action action ...]`
- `Railtie` for automatic integration into Rails apps
