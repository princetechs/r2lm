# frozen_string_literal: true

require 'json'
require 'fileutils'
require 'securerandom'
require_relative 'memory_interface'

module R2lm
  # Base memory class following SOLID principles
  # Single Responsibility: Core memory storage and retrieval
  # Open/Closed: Extensible for different memory types
  # Liskov Substitution: Subclasses can replace base class
  # Interface Segregation: Clean, focused interface
  # Dependency Inversion: Depends on abstractions, not concretions
  class BaseMemory
    include MemoryInterface
    attr_reader :file_path

    # Default configuration
    DEFAULT_FILENAME = 'memories.json'
    DEFAULT_DIRECTORY = Dir.pwd
    ENV_VAR_NAME = 'R2LM_MEMORY_PATH'

    def initialize(file_path = nil)
      @file_path = determine_file_path(file_path)
      ensure_file_exists
    end

    # Core memory operations - these can be overridden by subclasses
    def store(content, category: nil, importance: 'medium', tags: [])
      memory = build_memory_object(content, category, importance, tags)
      save_memory(memory)
      memory
    end

    def get(id = nil)
      memories = load_memories
      
      if id
        memories['memories']&.find { |m| m['id'] == id }
      else
        memories['memories'] || []
      end
    end

    def update(id, **attributes)
      memories = load_memories
      memory = memories['memories']&.find { |m| m['id'] == id }
      
      return nil unless memory

      attributes.each do |key, value|
        memory[key.to_s] = value
      end
      
      memory['updated_at'] = Time.now.iso8601
      save_memories(memories)
      memory
    end

    def delete(id)
      memories = load_memories
      memories['memories']&.reject! { |m| m['id'] == id }
      save_memories(memories)
    end

    def search(category: nil, importance: nil, query: nil, tag: nil)
      memories = load_memories['memories'] || []
      
      memories.select do |memory|
        matches_search_criteria?(memory, category, importance, query, tag)
      end
    end

    # Utility methods
    def count
      memories = load_memories
      memories['memories']&.length || 0
    end

    def categories
      memories = load_memories['memories'] || []
      memories.map { |m| m['category'] }.compact.uniq
    end

    def tags
      memories = load_memories['memories'] || []
      memories.flat_map { |m| m['tags'] }.compact.uniq
    end

    def by_category(category)
      search(category: category)
    end

    def by_importance(importance)
      search(importance: importance)
    end

    def by_tag(tag)
      search(tag: tag)
    end

    def change_file_path(new_file_path)
      @file_path = determine_file_path(new_file_path)
      ensure_file_exists
    end

    def working_directory
      File.dirname(@file_path)
    end

    def filename
      File.basename(@file_path)
    end

    def absolute_path?
      File.absolute_path(@file_path) == @file_path
    end

    # Hook methods for subclasses to override
    protected

    def build_memory_object(content, category, importance, tags)
      {
        'id' => generate_id,
        'content' => content,
        'category' => category,
        'importance' => importance,
        'tags' => normalize_tags(tags),
        'created_at' => Time.now.iso8601
      }
    end

    def save_memory(memory)
      memories = load_memories
      memories['memories'] ||= []
      memories['memories'] << memory
      save_memories(memories)
    end

    def matches_search_criteria?(memory, category, importance, query, tag)
      matches_category = category.nil? || memory['category'] == category
      matches_importance = importance.nil? || memory['importance'] == importance
      matches_query = query.nil? || memory['content'].downcase.include?(query.downcase)
      matches_tag = tag.nil? || memory['tags'].include?(tag)

      matches_category && matches_importance && matches_query && matches_tag
    end

    def normalize_tags(tags)
      tags.is_a?(Array) ? tags : [tags].compact
    end

    private

    def determine_file_path(file_path)
      return file_path if file_path && !file_path.empty?
      
      env_path = ENV[ENV_VAR_NAME]
      return env_path if env_path && !env_path.empty?
      
      File.join(DEFAULT_DIRECTORY, DEFAULT_FILENAME)
    end

    def ensure_file_exists
      return if File.exist?(@file_path)

      FileUtils.mkdir_p(File.dirname(@file_path)) unless File.dirname(@file_path).empty?
      save_memories({ 'memories' => [] })
    end

    def load_memories
      return { 'memories' => [] } unless File.exist?(@file_path)

      begin
        JSON.parse(File.read(@file_path))
      rescue JSON::ParserError
        { 'memories' => [] }
      end
    end

    def save_memories(memories)
      File.write(@file_path, JSON.pretty_generate(memories))
    end

    def generate_id
      SecureRandom.uuid
    end
  end
end
