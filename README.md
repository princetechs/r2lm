# R2LM - Ruby Long-term Memory Gem

A simple, universal gem for profile-based memory management in Ruby applications.

## 🚀 Quick Start

```ruby
# Basic usage
require 'r2lm'

# Initialize memory for a user
memory = R2lm.profile("path/to/memories.json", user_id: 123)

# Store profile information
memory.store_profile("User's name is John", category: 'name', importance: 'high')
memory.store_profile("User works as a developer", category: 'personal_facts')
memory.store_profile("User loves Ruby", category: 'preferences')

# Get relevant memories for a query
context = memory.build_context(query: "What do you know about me?")
# => "Name: User's name is John | Personal facts: User works as a developer | Preferences: User loves Ruby"

# Build conversation summary
summary = memory.build_conversation_summary([
  { role: 'user', content: 'What is my name?' },
  { role: 'assistant', content: 'Your name is John!' }
])
# => "User asked about name, AI confirmed: Your name is John!"
```

## 🎯 Profile-Based Memory

R2LM automatically categorizes and manages different types of user information:

- **Name**: Personal identification
- **Personal Facts**: Work, experience, background
- **Preferences**: Likes, dislikes, choices
- **Goals**: Aspirations, plans, dreams
- **Skills**: Knowledge, expertise, abilities
- **Projects**: Work, creations, developments
- **Events**: Important dates, milestones
- **Friends & Family**: Relationships
- **Conversation**: Chat history summaries

## 🔧 Advanced Usage

### Custom Storage Path
```ruby
# Store in specific directory
memory = R2lm.setup("/app/storage/memories", user_id: 456)
```

### Memory Helpers
```ruby
# Quick operations
R2lm.remember(memory, "User prefers dark mode", category: 'preferences')
context = R2lm.recall(memory, query: "What are user preferences?")
summary = R2lm.summarize(memory, conversation_messages)
```

### Direct Memory Access
```ruby
# Get all memories
all_memories = memory.get

# Get by category
name_memories = memory.by_category('name')

# Get by importance
high_priority = memory.by_importance('high')

# Search with tags
tagged_memories = memory.search(tag: 'important')
```

## 🏗️ Integration Examples

### Rails Application
```ruby
# app/services/memory_service.rb
class MemoryService
  def initialize(user)
    @memory = R2lm.profile(
      Rails.root.join('storage', 'memories', "user_#{user.id}.json"),
      user_id: user.id
    )
  end

  def store(content, category: nil, importance: 'medium')
    @memory.store_profile(content, category: category, importance: importance)
  end

  def get_context(query: nil)
    @memory.build_context(query: query)
  end
end
```

### Sinatra Application
```ruby
# app.rb
require 'r2lm'

get '/chat' do
  memory = R2lm.profile("memories.json", user_id: session[:user_id])
  context = memory.build_context(query: params[:message])
  
  # Use context in AI prompt
  ai_response = generate_response(context, params[:message])
  
  # Store new information
  memory.store_profile(extract_facts(ai_response))
  
  ai_response
end
```

### CLI Tool
```ruby
#!/usr/bin/env ruby
require 'r2lm'

memory = R2lm.profile("~/.my_memories.json")

case ARGV[0]
when 'remember'
  memory.store_profile(ARGV[1], category: ARGV[2])
  puts "Remembered: #{ARGV[1]}"
when 'recall'
  context = memory.build_context(query: ARGV[1])
  puts "Context: #{context}"
end
```

## 🎨 Memory Categories

R2LM automatically detects categories from content:

```ruby
# Automatic categorization
memory.store_profile("My name is Alice")           # → category: 'name'
memory.store_profile("I work as a designer")      # → category: 'personal_facts'
memory.store_profile("I love coffee")             # → category: 'preferences'
memory.store_profile("I want to learn AI")       # → category: 'goals'
memory.store_profile("I know Photoshop")          # → category: 'skills'
memory.store_profile("I'm building a website")   # → category: 'projects'
```

## 🔍 Smart Memory Retrieval

### Query-Aware Context
```ruby
# Different queries return different relevant memories
memory.build_context(query: "What is my name?")
# => "Name: My name is Alice"

memory.build_context(query: "What do I do for work?")
# => "Personal facts: I work as a designer | Skills: I know Photoshop"
```

### Importance-Based Sorting
```ruby
# High importance memories are prioritized
memory.store_profile("Critical deadline", importance: 'high')
memory.store_profile("Nice to have", importance: 'low')

# High importance appears first in context
context = memory.build_context(query: "What should I focus on?")
# => "Personal facts: Critical deadline | Preferences: Nice to have"
```

## 📊 Performance Features

- **Token Optimization**: Compact context building for AI prompts
- **Smart Caching**: Efficient memory retrieval and storage
- **JSON Storage**: Fast file-based persistence
- **Minimal Dependencies**: Lightweight and fast

## 🧪 Testing

```ruby
# Test memory operations
require 'r2lm'

RSpec.describe R2lm::ProfileMemory do
  let(:memory) { R2lm.profile("test_memories.json") }

  it "stores and retrieves profile information" do
    memory.store_profile("Test user", category: 'name')
    context = memory.build_context(query: "What is the user's name?")
    expect(context).to include("Test user")
  end
end
```

## 📦 Installation

```bash
# Add to Gemfile
gem 'r2lm', path: '../r2lm'

# Or install from source
git clone https://github.com/yourusername/r2lm.git
cd r2lm
bundle install
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Submit a pull request

## 📄 License

MIT License - see LICENSE file for details.

---

**R2LM**: Simple, universal profile-based memory management for Ruby applications. 🚀
