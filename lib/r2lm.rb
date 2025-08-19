# frozen_string_literal: true

require_relative "r2lm/version"
require_relative "r2lm/memory_interface"
require_relative "r2lm/base_memory"
require_relative "r2lm/profile_memory"
require_relative "r2lm/memory_factory"

module R2lm
  class Error < StandardError; end
  
  # Profile-based memory management
  def self.profile(storage_path, user_id: nil)
    MemoryFactory.profile(storage_path, user_id: user_id)
  end

  # Simple memory management
  def self.simple(storage_path)
    MemoryFactory.simple(storage_path)
  end

  # Quick setup for common use cases
  def self.setup(storage_dir, user_id: nil, type: :profile)
    MemoryFactory.setup(storage_dir, user_id: user_id, type: type)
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
