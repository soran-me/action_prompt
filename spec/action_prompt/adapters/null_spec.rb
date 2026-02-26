# frozen_string_literal: true

require "spec_helper"

RSpec.describe ActionPrompt::Adapters::Null do
  subject(:adapter) { described_class.new }

  describe "#complete" do
    it "returns nil without raising" do
      result = adapter.complete("Any prompt", { model: "gpt-4o" })
      expect(result).to be_nil
    end
  end
end
