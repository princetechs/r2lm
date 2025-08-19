# R2LM Gem Architecture - SOLID Principles Implementation

## 🏗️ **Architecture Overview**

The R2LM gem follows **SOLID principles** to create a clean, extensible, and maintainable memory management system.

```
┌─────────────────────────────────────────────────────────────┐
│                    R2LM Module                             │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────┐ │
│  │   Interface     │  │    Factory      │  │   Helpers   │ │
│  │ MemoryInterface │  │ MemoryFactory   │  │ remember()  │ │
│  └─────────────────┘  └─────────────────┘  │ recall()    │ │
│           ▲                    ▲           │ summarize() │ │
│           │                    │           └─────────────┘ │
│  ┌─────────────────┐  ┌─────────────────┐                 │
│  │   BaseMemory    │  │  ProfileMemory  │                 │
│  │   (Concrete)    │  │   (Concrete)    │                 │
│  └─────────────────┘  └─────────────────┘                 │
│           ▲                    ▲                           │
│           │                    │                           │
│           │                    │                           │
│           │                    │                           │
└─────────────────────────────────────────────────────────────┘
```

## 🔧 **SOLID Principles Implementation**

### **1. Single Responsibility Principle (SRP)**

Each class has one reason to change:

- **`BaseMemory`**: Core memory storage and retrieval
- **`ProfileMemory`**: Profile-specific memory operations

- **`MemoryFactory`**: Memory instance creation
- **`MemoryInterface`**: Contract definition

### **2. Open/Closed Principle (OCP)**

The system is open for extension but closed for modification:

```ruby
# Extend with new memory types without modifying existing code
class CustomMemory < BaseMemory
  def custom_method
    # Custom functionality
  end
end

# Use through factory
memory = R2lm.create(CustomMemory, "custom.json")
```

### **3. Liskov Substitution Principle (LSP)**

Subclasses can replace base classes:

```ruby
# Any of these can be used interchangeably
memories = [
  BaseMemory.new("memories.json"),
  ProfileMemory.new("memories.json", user_id: 123)
]

memories.each do |memory|
  memory.store("Content")  # All work the same way
end
```

### **4. Interface Segregation Principle (ISP)**

Clients depend only on methods they use:

```ruby
# MemoryInterface defines only essential methods
module MemoryInterface
  def store(content, **options)
    raise NotImplementedError
  end
  
  def get(id = nil)
    raise NotImplementedError
  end
  
  # ... other essential methods
end

# Clients can implement only what they need
class MinimalMemory
  include MemoryInterface
  
  def store(content, **options)
    # Implementation
  end
  
  def get(id = nil)
    # Implementation
  end
end
```

### **5. Dependency Inversion Principle (DIP)**

High-level modules depend on abstractions, not concretions:

```ruby
# MemoryFactory depends on MemoryInterface (abstraction)
class MemoryFactory
  def self.create(memory_class, storage_path, **options)
    # memory_class must implement MemoryInterface
    memory_class.new(storage_path, **options)
  end
end

# Not on concrete classes like ProfileMemory
```

## 🏛️ **Class Responsibilities**

### **`MemoryInterface`**
- **Purpose**: Define the contract for memory operations
- **Responsibility**: Interface definition
- **Methods**: Core memory operations (store, get, update, delete, search)

### **`BaseMemory`**
- **Purpose**: Provide core memory functionality
- **Responsibility**: File I/O, JSON handling, basic operations
- **Inheritance**: Implements `MemoryInterface`
- **Extension**: Hook methods for subclasses



### **`ProfileMemory`**
- **Purpose**: Profile-based memory management
- **Responsibility**: Smart categorization, context building, relevance scoring
- **Inheritance**: Extends `BaseMemory`
- **Customization**: Profile-specific methods and logic

### **`MemoryFactory`**
- **Purpose**: Create memory instances
- **Responsibility**: Instance creation and validation
- **Dependencies**: Depends on `MemoryInterface`
- **Flexibility**: Supports custom memory types

## 🔄 **Memory Flow**

### **1. Initialization**
```ruby
# Factory creates appropriate memory type
memory = R2lm.profile("memories.json", user_id: 123)
# ↓
MemoryFactory.profile("memories.json", user_id: 123)
# ↓
ProfileMemory.new("memories.json", user_id: 123)
# ↓
BaseMemory.new("memories.json") + ProfileMemory initialization
```

### **2. Memory Operations**
```ruby
# Store memory
memory.store_profile("User loves Ruby", category: 'preferences')
# ↓
ProfileMemory#store_profile (profile-specific logic)
# ↓
BaseMemory#store (core storage logic)
# ↓
File I/O and JSON handling
```

### **3. Memory Retrieval**
```ruby
# Get context
context = memory.build_context(query: "What do you know?")
# ↓
ProfileMemory#build_context (profile-specific logic)
# ↓
ProfileMemory#get_relevant_memories (relevance scoring)
# ↓
BaseMemory#search (core search logic)
# ↓
Return filtered, sorted memories
```

## 🚀 **Extension Points**

### **Custom Memory Types**
```ruby
class DatabaseMemory < BaseMemory
  def initialize(connection_string)
    @connection = establish_connection(connection_string)
    super("database://#{connection_string}")
  end
  
  protected
  
  def load_memories
    # Override to load from database
    @connection.query("SELECT * FROM memories")
  end
  
  def save_memories(memories)
    # Override to save to database
    @connection.execute("INSERT INTO memories VALUES ...")
  end
end

# Use through factory
memory = R2lm.create(DatabaseMemory, "postgresql://localhost/memories")
```

### **Custom Profile Logic**
```ruby
class BusinessProfileMemory < ProfileMemory
  CUSTOM_CATEGORIES = %w[clients projects invoices].freeze
  
  def detect_category(content)
    # Custom business logic
    super || business_detection(content)
  end
  
  def build_business_context(query)
    # Business-specific context building
    build_context(query: query, business_focus: true)
  end
end
```

### **Custom Factories**
```ruby
class BusinessMemoryFactory < MemoryFactory
  def self.business_profile(storage_path, company_id)
    BusinessProfileMemory.new(storage_path, company_id: company_id)
  end
end
```

## 📊 **Benefits of This Architecture**

### **Maintainability**
- **Clear separation** of concerns
- **Easy to modify** individual components
- **Consistent patterns** across the system

### **Extensibility**
- **Add new memory types** without changing existing code
- **Customize behavior** through inheritance
- **Plugin architecture** for different storage backends

### **Testability**
- **Mock interfaces** for testing
- **Isolated components** for unit testing
- **Clear dependencies** for integration testing

### **Reusability**
- **Base classes** can be used independently
- **Interface compliance** ensures compatibility
- **Factory pattern** simplifies usage

## 🔍 **Testing Strategy**

### **Unit Tests**
```ruby
# Test each class in isolation
RSpec.describe BaseMemory do
  it "stores and retrieves memories" do
    memory = BaseMemory.new("test.json")
    memory.store("Test content")
    expect(memory.get.first['content']).to eq("Test content")
  end
end
```

### **Integration Tests**
```ruby
# Test complete workflows
RSpec.describe "Memory Workflow" do
  it "creates profile memory and stores data" do
    memory = R2lm.profile("test.json", user_id: 123)
    memory.store_profile("User loves Ruby")
    context = memory.build_context(query: "What do you know?")
    expect(context).to include("Ruby")
  end
end
```

### **Interface Tests**
```ruby
# Test interface compliance
RSpec.describe "MemoryInterface Compliance" do
  it "ensures all memory types implement required methods" do
    memory_types = [BaseMemory, ProfileMemory]
    
    memory_types.each do |memory_class|
      memory = memory_class.new("test.json")
      expect(memory).to respond_to(:store)
      expect(memory).to respond_to(:get)
      expect(memory).to respond_to(:search)
    end
  end
end
```

## 🌟 **Future Enhancements**

### **Planned Extensions**
- **RedisMemory**: Redis-based storage backend
- **EncryptedMemory**: Encrypted memory storage
- **DistributedMemory**: Multi-node memory sharing
- **StreamingMemory**: Real-time memory updates

### **Plugin System**
- **Storage plugins** for different backends
- **Categorization plugins** for custom logic
- **Relevance plugins** for custom scoring
- **Export plugins** for different formats

---

**This architecture ensures R2LM is not just a gem, but a foundation for building sophisticated memory management systems that follow software engineering best practices.** 🚀
