# frozen_string_literal: true

require 'json'
require 'fileutils'
require 'securerandom'

module R2lm
  class SimpleMemory
    attr_reader :file_path

    # Default configuration
    DEFAULT_FILENAME = 'memories.json'
    DEFAULT_DIRECTORY = Dir.pwd
    ENV_VAR_NAME = 'R2LM_MEMORY_PATH'

    def initialize(file_path = nil)
      @file_path = determine_file_path(file_path)
      ensure_file_exists
    end

    # Store a memory with a simple structure
    def store(content, category: nil, importance: 'medium', tags: [])
      memory = {
        'content' => content,
        'category' => category,
        'importance' => importance,
        'tags' => tags.is_a?(Array) ? tags : [tags].compact,
        'created_at' => Time.now.iso8601,
        'id' => generate_id
      }

      memories = load_memories
      memories['memories'] ||= []
      memories['memories'] << memory
      save_memories(memories)

      memory
    end

    # Get all memories or a specific memory by ID
    def get(id = nil)
      memories = load_memories
      
      if id
        memories['memories']&.find { |m| m['id'] == id }
      else
        memories['memories'] || []
      end
    end

    # Simple search by category, importance, or content
    def search(category: nil, importance: nil, query: nil, tag: nil)
      memories = load_memories['memories'] || []
      
      memories.select do |memory|
        matches_category = category.nil? || memory['category'] == category
        matches_importance = importance.nil? || memory['importance'] == importance
        matches_query = query.nil? || memory['content'].downcase.include?(query.downcase)
        matches_tag = tag.nil? || memory['tags'].include?(tag)

        matches_category && matches_importance && matches_query && matches_tag
      end
    end

    # Update a memory
    def update(id, content: nil, category: nil, importance: nil, tags: nil)
      memories = load_memories
      memory = memories['memories']&.find { |m| m['id'] == id }
      
      return nil unless memory

      memory['content'] = content if content
      memory['category'] = category if category
      memory['importance'] = importance if importance
      memory['tags'] = tags if tags
      memory['updated_at'] = Time.now.iso8601
      
      save_memories(memories)
      memory
    end

    # Delete a memory
    def delete(id)
      memories = load_memories
      memories['memories']&.reject! { |m| m['id'] == id }
      save_memories(memories)
    end

    # Get memory count
    def count
      memories = load_memories
      memories['memories']&.length || 0
    end

    # Get all categories
    def categories
      memories = load_memories['memories'] || []
      memories.map { |m| m['category'] }.compact.uniq
    end

    # Get all tags
    def tags
      memories = load_memories['memories'] || []
      memories.flat_map { |m| m['tags'] }.compact.uniq
    end

    # Get memories by importance
    def by_importance(importance)
      search(importance: importance)
    end

    # Get memories by category
    def by_category(category)
      search(category: category)
    end

    # Get memories by tag
    def by_tag(tag)
      search(tag: tag)
    end

    # Change the file path after initialization
    def change_file_path(new_file_path)
      @file_path = determine_file_path(new_file_path)
      ensure_file_exists
    end

    # Get the current working directory for the memory file
    def working_directory
      File.dirname(@file_path)
    end

    # Get just the filename without the path
    def filename
      File.basename(@file_path)
    end

    # Check if the current file path is absolute
    def absolute_path?
      File.absolute_path(@file_path) == @file_path
    end

    private

    def determine_file_path(file_path)
      # Priority order:
      # 1. Explicitly passed file_path
      # 2. Environment variable R2LM_MEMORY_PATH
      # 3. Default filename in current directory
      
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
