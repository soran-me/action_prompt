# frozen_string_literal: true

require "spec_helper"

RSpec.describe ActionPrompt::Message do
  let(:prompt_instance) { GreetingPrompt.new }
  let(:options)         { { model: "gpt-4o-mini", temperature: 0.5 } }

  subject(:message) do
    prompt_instance.send(:process, :hello, "Alice")
    ActionPrompt::Message.new(prompt_instance, "hello", options)
  end

  describe "#deliver_now" do
    it "calls complete on the configured adapter" do
      adapter = instance_double(ActionPrompt::Adapters::Test, complete: "Hello, Alice!")
      ActionPrompt.configure { |c| c.adapter = adapter }

      message.deliver_now

      expect(adapter).to have_received(:complete).with(anything, options)
    end

    it "records the delivery in the Test adapter" do
      allow(message).to receive(:body).and_return("Say hello to Alice.")
      message.deliver_now

      last = ActionPrompt::Adapters::Test.deliveries.last
      expect(last[:prompt]).to eq("Say hello to Alice.")
      expect(last[:options]).to eq(options)
    end
  end

  describe "#deliver_later" do
    it "raises NotImplementedError" do
      expect { message.deliver_later }.to raise_error(NotImplementedError)
    end
  end

  describe "#inspect / #to_s" do
    it "includes the action name and options" do
      expect(message.inspect).to include("hello")
      expect(message.inspect).to include("gpt-4o-mini")
    end
  end
end
