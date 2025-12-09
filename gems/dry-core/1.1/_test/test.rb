# frozen_string_literal: true

# Test file for dry-core RBS validation
# This exercises the public API to verify our type definitions

require "dry/core"

# === Constants ===

class ConstantsUser
  include Dry::Core::Constants

  def empty_defaults
    arr = EMPTY_ARRAY
    hsh = EMPTY_HASH
    opts = EMPTY_OPTS
    set = EMPTY_SET
    str = EMPTY_STRING
    identity = IDENTITY

    # Test Undefined (accessed via Constants module since we included it)
    undef_val = Dry::Core::Constants::Undefined
    undef_val.to_s
    undef_val.inspect

    # Undefined.default with value
    result = Dry::Core::Constants::Undefined.default(nil, "fallback")

    # Undefined.default with block
    result2 = Dry::Core::Constants::Undefined.default(Dry::Core::Constants::Undefined) { "computed" }

    # Undefined.map - transforms value if not Undefined
    mapped = Dry::Core::Constants::Undefined.map("hello") { |s| s.upcase }
    # When passed Undefined, returns Undefined (block not called)
    unchanged = Dry::Core::Constants::Undefined.map(Dry::Core::Constants::Undefined) { |_s| "never called" }

    # Undefined.coalesce
    first_defined = Dry::Core::Constants::Undefined.coalesce(Dry::Core::Constants::Undefined, nil, "found")
  end
end

# === ClassAttributes ===

class AttributeExample
  extend Dry::Core::ClassAttributes

  defines :adapter, type: Symbol
  defines :timeout, type: Integer, coerce: ->(v) { v.to_i }

  adapter :postgres
  timeout 30
end

class AttributeChild < AttributeExample
  adapter :mysql
end

# Verify inheritance
_parent_adapter = AttributeExample.adapter
_child_adapter = AttributeChild.adapter

# === Memoizable ===

class MemoExample
  include Dry::Core::Memoizable

  def expensive
    sleep(0.001)
    rand
  end
  memoize :expensive

  def with_args(x, y)
    x + y
  end
  memoize :with_args
end

obj = MemoExample.new
_first = obj.expensive
_same = obj.expensive  # Should return cached value
_sum = obj.with_args(1, 2)

# === Equalizer ===

class EqualizableUser
  include Dry.Equalizer(:id, :email)

  attr_reader :id, :email, :name

  def initialize(id, email, name)
    @id = id
    @email = email
    @name = name
  end
end

user1 = EqualizableUser.new(1, "a@b.com", "Alice")
user2 = EqualizableUser.new(1, "a@b.com", "Bob")
user3 = EqualizableUser.new(2, "c@d.com", "Alice")

# Equality based on id and email only
_eq = user1 == user2      # true (same id and email)
_neq = user1 == user3     # false (different id)
_eql = user1.eql?(user2)  # true
_hash = user1.hash        # Integer

# Equalizer with options
class ImmutableValue
  include Dry::Core::Equalizer.new(:value, immutable: true, inspect: false)

  attr_reader :value

  def initialize(value)
    @value = value
  end
end

# === Dry.Equalizer factory method ===
_equalizer_module = Dry.Equalizer(:foo, :bar)
_equalizer_module2 = Dry::Core.Equalizer(:foo, :bar, immutable: true)
