# frozen_string_literal: true

require_relative "r2lm/version"
require_relative "r2lm/simple_memory"
require_relative "r2lm/profile_memory"

module R2lm
  class Error < StandardError; end
  
  # Profile-based memory management
  def self.profile(storage_path, user_id: nil)
    ProfileMemory.new(storage_path, user_id: user_id)
  end

  # Quick setup for common use cases
  def self.setup(storage_dir, user_id: nil)
    storage_path = File.join(storage_dir, "user_#{user_id}_memories.json")
    profile(storage_path, user_id: user_id)
  end

  # Memory helpers for common operations
  def self.remember(memory, content, category: nil, importance: 'medium')
    memory.store_profile(content, category: category, importance: importance)
  end

  def self.recall(memory, query: nil, limit: 5)
    memory.build_context(query: query, limit: limit)
  end

  def self.summarize(memory, messages, limit: 3)
    memory.build_conversation_summary(messages, limit: limit)
  end
end
