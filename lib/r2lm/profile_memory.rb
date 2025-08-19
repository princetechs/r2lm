# frozen_string_literal: true

require_relative 'base_memory'

module R2lm
  # Profile-based memory management for universal use
  # Handles user profiles, preferences, and long-term memory
  # Extends BaseMemory for profile-specific functionality
  class ProfileMemory < BaseMemory
    PROFILE_CATEGORIES = %w[
      name personal_facts preferences goals skills 
      projects events friends family conversation
    ].freeze

    def initialize(storage_path, user_id: nil)
      super(storage_path)
      @user_id = user_id
    end

    # Store profile information with automatic categorization
    def store_profile(content, category: nil, importance: 'medium', tags: [])
      # Auto-detect category if not provided
      detected_category = category || detect_category(content)
      
      # Add profile-specific tags
      profile_tags = tags + ['profile', 'long_term']
      profile_tags << "user_#{@user_id}" if @user_id
      
      store(content, category: detected_category, importance: importance, tags: profile_tags)
    end

    # Get comprehensive profile summary
    def get_profile_summary(limit: 10)
      profile_memories = []
      
      PROFILE_CATEGORIES.each do |category|
        memories = by_category(category).first(limit / PROFILE_CATEGORIES.length)
        profile_memories.concat(memories)
      end
      
      # Sort by importance and recency
      profile_memories.sort_by { |m| [importance_score(m['importance']), m['created_at']] }
                     .reverse
                     .first(limit)
    end

    # Get memories relevant to a specific query
    def get_relevant_memories(query, limit: 5)
      return [] if query.nil? || query.empty?
      
      query_words = query.downcase.split(/\W+/)
      relevant_memories = []
      
      all_memories = get
      all_memories.each do |memory|
        content_words = memory['content'].to_s.downcase.split(/\W+/)
        
        # Check relevance score
        relevance_score = calculate_relevance(query_words, content_words, memory['importance'])
        
        if relevance_score > 0
          memory['relevance_score'] = relevance_score
          relevant_memories << memory
        end
      end
      
      # Sort by relevance and importance, limit results
      relevant_memories.sort_by { |m| [m['relevance_score'], importance_score(m['importance'])] }
                      .reverse
                      .first(limit)
    end

    # Build compact memory context for AI prompts
    def build_context(query: nil, limit: 5)
      memories = if query && !query.empty?
                   get_relevant_memories(query, limit: limit)
                 else
                   get_profile_summary(limit: limit)
                 end
      
      return "" if memories.nil? || memories.empty?
      
      # Build compact context: "Name: Sandip | Job: Developer | Skills: Ruby"
      memories.map do |memory|
        category = memory['category'].gsub('_', ' ').capitalize
        "#{category}: #{memory['content']}"
      end.join(" | ")
    end

    # Build conversation summary
    def build_conversation_summary(messages, limit: 3)
      return "" if messages.nil? || messages.empty?
      
      recent = messages.last(limit)
      summary_parts = []
      
      recent.each_cons(2) do |user_msg, ai_msg|
        if user_msg[:role] == 'user' && ai_msg[:role] == 'assistant'
          user_content = user_msg[:content].to_s.downcase
          ai_content = ai_msg[:content].to_s
          
          # Extract key information from the exchange
          if user_content.include?('name')
            summary_parts << "User asked about name, AI confirmed: #{ai_content[0..50]}"
          elsif user_content.include?('work') || user_content.include?('do')
            summary_parts << "User asked about work, AI confirmed: #{ai_content[0..50]}"
          elsif user_content.include?('ruby') || user_content.include?('programming')
            summary_parts << "User asked about Ruby/programming, AI confirmed: #{ai_content[0..50]}"
          else
            summary_parts << "User: #{user_content[0..30]} | AI: #{ai_content[0..30]}"
          end
        end
      end
      
      summary_parts.join(" | ")
    end

    private

    def detect_category(content)
      content_lower = content.downcase
      
      case content_lower
      when /name|call|called/
        'name'
      when /work|job|profession|career|developer|engineer/
        'personal_facts'
      when /like|prefer|enjoy|love|hate|dislike/
        'preferences'
      when /goal|want|plan|aspire|dream/
        'goals'
      when /skill|know|learn|expert|experience/
        'skills'
      when /project|build|create|develop/
        'projects'
      when /ruby|rails|programming|coding/
        'skills'
      else
        'personal_facts'
      end
    end

    def calculate_relevance(query_words, content_words, importance)
      relevance = 0
      
      query_words.each do |query_word|
        content_words.each do |content_word|
          if content_word.include?(query_word) || query_word.include?(content_word)
            relevance += 2
          end
        end
      end
      
      # Boost by importance
      relevance += importance_score(importance)
      relevance
    end

    def importance_score(importance)
      case importance
      when 'high' then 3
      when 'medium' then 2
      when 'low' then 1
      else 1
      end
    end
  end
end

