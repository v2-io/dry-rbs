# frozen_string_literal: true

source "https://rubygems.org"

ruby ">= 3.2"

# The dry-rb gems we're creating RBS definitions for
# Pinned to specific versions matching our RBS definitions

# Foundational (no dry-* dependencies)
gem "dry-core", "~> 1.1.0"
gem "dry-inflector", "~> 1.2.0"
gem "dry-initializer", "~> 3.2.0"

# Second tier (depend on foundational)
gem "dry-configurable", "~> 1.3.0"
gem "dry-logic", "~> 1.6.0"

# Third tier
gem "dry-types", "~> 1.8.0"
gem "dry-monads", "~> 1.9.0"

# Fourth tier
gem "dry-struct", "~> 1.8.0"
gem "dry-schema", "~> 1.14.0"

# Fifth tier
gem "dry-validation", "~> 1.11.0"

group :development do
  # RBS tooling
  gem "rbs", "~> 3.9"
  gem "steep", "~> 1.10"

  # Testing
  gem "rake", "~> 13.0"
  gem "minitest", "~> 5.25"

  # For exploring gem internals
  gem "pry", "~> 0.14"
end
