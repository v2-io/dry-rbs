# frozen_string_literal: true

# Test file for dry-schema RBS validation
# Exercises the public API to verify type definitions
#
# Note: DSL blocks use instance_eval and cannot be statically typed.
# steep:ignore directives wrap those sections.

require "dry-schema"

# === Basic Schema Definition ===

# steep:ignore:start
UserSchema = Dry::Schema.define do
  required(:name).filled(:string)
  required(:age).value(:integer, gt?: 0)
end
# steep:ignore:end

result = UserSchema.call(name: "John", age: 30)
_success = result.success?
_failure = result.failure?
_output = result.to_h
_name = result[:name]
_has_age = result.key?(:age)

# === Error Handling ===

bad_result = UserSchema.call(name: "", age: -5)
_is_failure = bad_result.failure?
errors = bad_result.errors
_errors_hash = errors.to_h
_name_errors = errors[:name]
_has_error = bad_result.error?(:age)

# Iterate over messages
errors.each do |msg|
  _text = msg.text
  _path = msg.path
end

# === Params Schema ===

# steep:ignore:start
ParamsSchema = Dry::Schema.Params do
  required(:email).filled(:string)
  optional(:phone).maybe(:string)
end
# steep:ignore:end

params_result = ParamsSchema.call(email: "test@example.com")
_email = params_result[:email]

# === JSON Schema ===

# steep:ignore:start
JSONSchema = Dry::Schema.JSON do
  required(:id).filled(:integer)
  required(:data).hash do
    required(:type).filled(:string)
  end
end
# steep:ignore:end

json_result = JSONSchema.call(id: 1, data: { type: "test" })
_id = json_result[:id]

# === Nested Schemas ===

# steep:ignore:start
AddressSchema = Dry::Schema.define do
  required(:street).filled(:string)
  required(:city).filled(:string)
end

PersonSchema = Dry::Schema.define do
  required(:name).filled(:string)
  required(:address).hash do
    required(:street).filled(:string)
    required(:city).filled(:string)
  end
end
# steep:ignore:end

person_result = PersonSchema.call(
  name: "Alice",
  address: { street: "123 Main", city: "NYC" }
)
_person_valid = person_result.success?

# === Array Schemas ===

# steep:ignore:start
TagsSchema = Dry::Schema.define do
  required(:tags).array(:string)
end
# steep:ignore:end

tags_result = TagsSchema.call(tags: ["ruby", "elixir"])
_tags = tags_result[:tags]

# === Maybe Types ===

# steep:ignore:start
ProfileSchema = Dry::Schema.define do
  required(:username).filled(:string)
  optional(:bio).maybe(:string)
end
# steep:ignore:end

profile_result = ProfileSchema.call(username: "user1")
_username = profile_result[:username]

# === Processor Methods ===

# Bracket syntax
_bracket_result = UserSchema[name: "Jane", age: 25]

# to_proc
schemas = [UserSchema, ParamsSchema]
_procs = schemas.map(&:to_proc)

# Merge schemas
MergedSchema = UserSchema.merge(ProfileSchema)
merged_result = MergedSchema.call(name: "Bob", age: 40, username: "bob")
_merged_valid = merged_result.success?

# Key map
_key_map = UserSchema.key_map

# Rules
_rules = UserSchema.rules

# Inspect
_inspect = UserSchema.inspect

# === Configuration ===

# steep:ignore:start
ConfiguredSchema = Dry::Schema.define do
  configure do |config|
    _messages = config.messages
  end

  required(:value).filled(:string)
end
# steep:ignore:end

# Global config
_global_config = Dry::Schema.config

# === Pattern Matching ===

pm_result = UserSchema.call(name: "Test", age: 21)
_deconstructed = pm_result.deconstruct_keys(nil)

# === Filter (pre-coercion predicates) ===

# steep:ignore:start
FilteredSchema = Dry::Schema.Params do
  required(:date).filter(format?: /\d{4}-\d{2}-\d{2}/).value(:date)
end
# steep:ignore:end

# === Before/After Hooks ===

# steep:ignore:start
HookedSchema = Dry::Schema.define do
  before(:rule_applier) do |result|
    result
  end

  after(:rule_applier) do |result|
    result
  end

  required(:data).filled(:string)
end
# steep:ignore:end

# === Message Set ===

invalid_result = UserSchema.call(name: 123, age: "not a number")
message_set = invalid_result.errors

_is_empty = message_set.empty?
_to_hash = message_set.to_h
_fetch = message_set.fetch(:name) rescue nil

# === Class-based Schema ===

# steep:ignore:start
class MyProcessor < Dry::Schema::Params
  define do
    required(:token).filled(:string)
  end
end
# steep:ignore:end

my_schema = MyProcessor.new
my_result = my_schema.call(token: "abc123")
_token = my_result[:token]
