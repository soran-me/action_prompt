# frozen_string_literal: true

# ---------------------------------------------------------------------------
# Shared test fixtures used across the spec suite.
# ---------------------------------------------------------------------------

# A minimal prompt that calls `prompt` with explicit options.
class GreetingPrompt < ActionPrompt::Base
  default model: "gpt-4o-mini"

  def hello(name)
    @name = name
    prompt(temperature: 0.5)
  end
end

# A prompt that sets a per-action model override.
class TranslationPrompt < ActionPrompt::Base
  def translate(text, target_language:)
    @text = text
    @target_language = target_language
    prompt(model: "gpt-4o", temperature: 0.2)
  end
end

# A prompt whose action method deliberately does NOT call `prompt`,
# testing the auto-message fallback in Base#process.
class SilentPrompt < ActionPrompt::Base
  def noop
    @computed = 42
    # intentionally no call to `prompt`
  end
end
