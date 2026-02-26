# frozen_string_literal: true

require "spec_helper"

RSpec.describe ActionPrompt::Adapters::Test do
  subject(:adapter) { described_class.new }

  after { described_class.clear_deliveries! }

  describe "#complete" do
    it "records the delivery in the class-level deliveries array" do
      adapter.complete("Hello, world!", { model: "gpt-4o" })

      expect(described_class.deliveries.length).to eq(1)
      expect(described_class.deliveries.first[:prompt]).to eq("Hello, world!")
      expect(described_class.deliveries.first[:options]).to eq(model: "gpt-4o")
    end

    it "returns a predictable canned response string" do
      result = adapter.complete("Prompt text.", { model: "gpt-4o-mini" })
      expect(result).to include("gpt-4o-mini")
    end

    it "accumulates multiple deliveries" do
      adapter.complete("First prompt.", {})
      adapter.complete("Second prompt.", {})
      expect(described_class.deliveries.length).to eq(2)
    end
  end

  describe ".clear_deliveries!" do
    it "empties the deliveries array" do
      adapter.complete("Some prompt.", {})
      described_class.clear_deliveries!
      expect(described_class.deliveries).to be_empty
    end
  end
end
