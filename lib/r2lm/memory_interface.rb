# frozen_string_literal: true

module R2lm
  # Memory interface defining the contract for memory operations
  # Interface Segregation Principle: Clients depend only on methods they use
  module MemoryInterface
    # Core memory operations
    def store(content, category: nil, importance: 'medium', tags: [])
      raise NotImplementedError, "#{self.class} must implement #store"
    end

    def get(id = nil)
      raise NotImplementedError, "#{self.class} must implement #get"
    end

    def update(id, **attributes)
      raise NotImplementedError, "#{self.class} must implement #update"
    end

    def delete(id)
      raise NotImplementedError, "#{self.class} must implement #delete"
    end

    def search(category: nil, importance: nil, query: nil, tag: nil)
      raise NotImplementedError, "#{self.class} must implement #search"
    end

    # Utility operations
    def count
      raise NotImplementedError, "#{self.class} must implement #count"
    end

    def categories
      raise NotImplementedError, "#{self.class} must implement #categories"
    end

    def tags
      raise NotImplementedError, "#{self.class} must implement #tags"
    end

    def by_category(category)
      raise NotImplementedError, "#{self.class} must implement #by_category"
    end

    def by_importance(importance)
      raise NotImplementedError, "#{self.class} must implement #by_importance"
    end

    def by_tag(tag)
      raise NotImplementedError, "#{self.class} must implement #by_tag"
    end

    # File operations
    def file_path
      raise NotImplementedError, "#{self.class} must implement #file_path"
    end

    def change_file_path(new_file_path)
      raise NotImplementedError, "#{self.class} must implement #change_file_path"
    end
  end
end
