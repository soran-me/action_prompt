# frozen_string_literal: true

require "spec_helper"
require "tmpdir"

RSpec.describe ActionPrompt::Renderer do
  # Build a tiny on-disk fixture: a prompt class + an ERB template.
  let(:view_root) { Dir.mktmpdir("action_prompt_renderer_spec") }

  let(:template_dir) do
    dir = File.join(view_root, "action_prompts", "greeting_prompt")
    FileUtils.mkdir_p(dir)
    dir
  end

  before do
    # Write a minimal ERB template into the tmp fixture directory.
    File.write(
      File.join(template_dir, "hello.text.erb"),
      "Hello, <%= @name %>! You have <%= @count %> messages.\n"
    )

    # Point the prompt class at our tmp view root.
    GreetingPrompt.view_paths = ActionView::PathSet.new([view_root])
  end

  after do
    FileUtils.rm_rf(view_root)
    GreetingPrompt.view_paths = ActionView::PathSet.new
  end

  describe "#render" do
    it "renders the ERB template with assigns from the prompt instance" do
      instance = GreetingPrompt.new
      instance.instance_variable_set(:@name, "Alice")
      instance.instance_variable_set(:@count, 5)

      renderer = described_class.new(instance, "hello")
      result = renderer.render

      expect(result.strip).to eq("Hello, Alice! You have 5 messages.")
    end

    it "raises ActionView::MissingTemplate for unknown templates" do
      instance = GreetingPrompt.new
      renderer = described_class.new(instance, "nonexistent_action")

      expect { renderer.render }.to raise_error(ActionView::MissingTemplate)
    end
  end
end
