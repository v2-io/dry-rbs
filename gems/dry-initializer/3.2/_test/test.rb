# frozen_string_literal: true

# Test file for dry-initializer RBS validation
# This exercises the public API to verify our type definitions

require "dry/initializer"

# === Basic Usage ===

class User
  extend Dry::Initializer

  # Required positional param
  param :name

  # Optional param with default
  param :role, default: -> { :guest }

  # Required keyword option
  option :email

  # Optional keyword option
  option :admin, default: -> { false }
end

user = User.new("Alice", email: "alice@example.com")
_name = user.name
_role = user.role
_email = user.email
_admin = user.admin

user_admin = User.new("Bob", :admin, email: "bob@example.com", admin: true)

# === With Type Coercion ===

# Simple callable type
StringType = ->(v) { v.to_s }
IntegerType = ->(v) { v.to_i }

class TypedUser
  extend Dry::Initializer

  param :name, StringType
  option :age, IntegerType, default: -> { 0 }
end

typed = TypedUser.new(123, age: "42")
_typed_name = typed.name  # "123"
_typed_age = typed.age    # 42

# === Reader Visibility ===

class PrivateAttrs
  extend Dry::Initializer

  param :public_name
  param :internal_id, reader: :private
  option :secret, reader: false
end

obj = PrivateAttrs.new("visible", 123, secret: "hidden")
_public = obj.public_name
# obj.internal_id  # would be private
# obj.secret       # no reader defined

# === Attribute Renaming ===

class RenamedAttrs
  extend Dry::Initializer

  param :input_name, as: :name
  option :input_email, as: :email
end

renamed = RenamedAttrs.new("Alice", input_email: "a@b.com")
_renamed_name = renamed.name
_renamed_email = renamed.email

# === Config Access ===

_config = User.dry_initializer
_attributes = User.dry_initializer.attributes

# === Using Dry::Initializer[] for custom null handling ===

module NilableInitializer
  extend Dry::Initializer[undefined: false]
end

class NilableUser
  extend NilableInitializer

  param :name
  option :email, optional: true  # will be nil if not provided, not Undefined
end

# === Using Dry::Initializer.define ===

UserParams = Dry::Initializer.define do
  param :name
  option :email
end

class DefinedUser
  include UserParams
end

defined_user = DefinedUser.new("Alice", email: "a@b.com")
_defined_name = defined_user.name

# === Inheritance ===

class BaseModel
  extend Dry::Initializer

  param :id
end

class Post < BaseModel
  param :title
  option :published, default: -> { false }
end

post = Post.new(1, "Hello", published: true)
_post_id = post.id
_post_title = post.title

# === Struct-like base class ===

class SimpleStruct < Dry::Initializer::Struct
  param :value
end

simple = SimpleStruct.new(42)
_simple_value = simple.value
