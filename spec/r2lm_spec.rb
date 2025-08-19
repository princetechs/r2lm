# frozen_string_literal: true

RSpec.describe R2lm do
  it "has a version number" do
    expect(R2lm::VERSION).not_to be nil
  end

  describe ".profile" do
    it "creates a ProfileMemory instance" do
      memory = R2lm.profile("test.json", user_id: 123)
      expect(memory).to be_a(R2lm::ProfileMemory)
      expect(memory.instance_variable_get(:@user_id)).to eq(123)
    end
  end

  describe ".simple" do
    it "creates a BaseMemory instance" do
      memory = R2lm.simple("test.json")
      expect(memory).to be_a(R2lm::BaseMemory)
    end
  end

  describe ".setup" do
    it "creates a profile memory with setup" do
      memory = R2lm.setup("/tmp", user_id: 123, type: :profile)
      expect(memory).to be_a(R2lm::ProfileMemory)
    end

    it "creates a simple memory with setup" do
      memory = R2lm.setup("/tmp", type: :simple)
      expect(memory).to be_a(R2lm::BaseMemory)
    end
  end

  describe ".remember" do
    it "stores a memory using the memory instance" do
      memory = R2lm.profile("test.json", user_id: 123)
      R2lm.remember(memory, "Test content", category: 'test')
      
      memories = memory.get
      expect(memories.any? { |m| m['content'] == 'Test content' }).to be true
    end
  end

  describe ".recall" do
    it "builds context from memory" do
      memory = R2lm.profile("test.json", user_id: 123)
      memory.store_profile("User's name is Alice", category: 'name')
      
      context = R2lm.recall(memory, query: "What is my name?")
      expect(context).to include("Alice")
    end
  end

  describe ".summarize" do
    it "builds conversation summary" do
      memory = R2lm.profile("test.json", user_id: 123)
      messages = [
        { role: 'user', content: 'What is my name?' },
        { role: 'assistant', content: 'Your name is Alice!' }
      ]
      
      summary = R2lm.summarize(memory, messages)
      expect(summary).to include("Alice")
    end
  end
end
