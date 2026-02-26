# frozen_string_literal: true

require "spec_helper"

RSpec.describe ActionPrompt::Base do
  describe ".default" do
    it "sets class-level default options" do
      expect(GreetingPrompt.default_options).to eq(model: "gpt-4o-mini")
    end

    it "does not bleed into sibling classes" do
      expect(TranslationPrompt.default_options).to be_empty
    end
  end

  describe ".method_missing (class-level action dispatch)" do
    it "returns an ActionPrompt::Message" do
      message = GreetingPrompt.hello("Alice")
      expect(message).to be_an(ActionPrompt::Message)
    end

    it "captures the action name on the message" do
      message = GreetingPrompt.hello("Bob")
      expect(message.action_name).to eq("hello")
    end

    it "raises NoMethodError for undefined actions" do
      expect { GreetingPrompt.undefined_action }.to raise_error(NoMethodError)
    end
  end

  describe ".respond_to_missing?" do
    it "returns true for defined action methods" do
      expect(GreetingPrompt.respond_to?(:hello)).to be(true)
    end

    it "returns false for undefined methods" do
      expect(GreetingPrompt.respond_to?(:nonexistent)).to be(false)
    end
  end

  describe "#prompt" do
    it "merges global config < class defaults < per-action options" do
      ActionPrompt.configure { |c| c.default_options = { temperature: 0.9 } }
      # GreetingPrompt has default model: "gpt-4o-mini"
      # hello() passes temperature: 0.5
      message = GreetingPrompt.hello("Charlie")

      expect(message.options).to eq(model: "gpt-4o-mini", temperature: 0.5)
    end

    it "per-action model overrides class default" do
      message = TranslationPrompt.translate("Bonjour", target_language: "Spanish")
      expect(message.options[:model]).to eq("gpt-4o")
    end
  end

  describe "silent action (no explicit prompt call)" do
    it "still returns a Message with merged defaults" do
      message = SilentPrompt.noop
      expect(message).to be_an(ActionPrompt::Message)
    end
  end
end
