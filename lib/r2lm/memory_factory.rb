# frozen_string_literal: true

require_relative 'memory_interface'

module R2lm
  # Memory factory following Dependency Inversion Principle
  # Depends on abstractions (MemoryInterface) not concretions
  class MemoryFactory
    # Create a profile-based memory instance
    def self.profile(storage_path, user_id: nil)
      ProfileMemory.new(storage_path, user_id: user_id)
    end

      # Create a simple memory instance (using BaseMemory)
  def self.simple(storage_path)
    BaseMemory.new(storage_path)
  end

    # Create a custom memory instance
    def self.create(memory_class, storage_path, **options)
      memory_class.new(storage_path, **options)
    end

    # Quick setup for common use cases
    def self.setup(storage_dir, user_id: nil, type: :profile)
      storage_path = File.join(storage_dir, "user_#{user_id}_memories.json")
      
      case type
      when :profile
        profile(storage_path, user_id: user_id)
      when :simple
        simple(storage_path)
      else
        raise ArgumentError, "Unknown memory type: #{type}"
      end
    end

    # Validate memory instance implements interface
    def self.valid?(memory_instance)
      memory_instance.is_a?(MemoryInterface)
    end
  end
end
