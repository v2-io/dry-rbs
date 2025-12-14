# frozen_string_literal: true

# Test file for dry-types RBS validation
# Exercises the public API to verify type definitions

require "dry-types"

# === Type Container Access ===

# Get types by string name
string_type = Dry::Types["string"]
integer_type = Dry::Types["integer"]
strict_string = Dry::Types["strict.string"]
coercible_int = Dry::Types["coercible.integer"]
optional_string = Dry::Types["optional.string"]

# Check if types are registered
_registered = Dry::Types.registered?("string")
_registered_class = Dry::Types.registered?(String)

# Container access
_container = Dry::Types.container
_type_map = Dry::Types.type_map

# Type identifier
_ident = Dry::Types.identifier(String)

# === Type Module Generation ===

# Create a types module using Dry.Types()
module TestTypes
  include Dry.Types()
end

# Access types from module (dynamic constants - not type-checkable)
# Types::String, Types::Integer, etc.

# Create with specific namespaces
module CoercibleTypes
  include Dry.Types(:coercible)
end

# Create with aliases
module AliasedTypes
  include Dry.Types(coercible: :Kernel)
end

# === Type Interface ===

# call and [] are equivalent
_called = string_type.call("hello")
_bracketed = string_type["hello"]

# call with block for safe coercion
_safe = integer_type.call("not an int") { |_| 0 }

# valid? checks without raising
_is_valid = string_type.valid?("hello")
_is_invalid = string_type.valid?(123)

# Case equality for pattern matching
_case_match = string_type === "hello"

# === Nominal Type ===

# Create nominal types directly
nominal_string = Dry::Types::Nominal.new(String)
_name = nominal_string.name
_primitive = nominal_string.primitive
_is_primitive = nominal_string.primitive?("hello")

# Type predicates
_is_default = nominal_string.default?
_is_constrained = nominal_string.constrained?
_is_optional = nominal_string.optional?

# Try for result-based coercion
result = nominal_string.try("hello")
_success = result.success?
_failure = result.failure?
_input = result.input

# === Builder Methods ===

# Sum type (|)
string_or_int = string_type | integer_type
_sum_result = string_or_int.call("hello")

# Intersection type (&)
# (typically used with custom types/constraints)

# Optional type
optional = string_type.optional
_opt_result = optional.call(nil)

# Constrained type
positive_int = integer_type.constrained(gt: 0)
_pos_result = positive_int.call(5)

# Default value
with_default = string_type.default("default_value".freeze)
_default_result = with_default.call

# Default with callable
with_callable = string_type.default { "computed".freeze }

# Enum type
status = string_type.enum("pending", "active", "inactive")
_enum_result = status.call("active")
_enum_values = status.values
_enum_mapping = status.mapping
_includes = status.include?("active")

# Lax type (returns input on failure)
lax_int = integer_type.lax
_lax_result = lax_int.call("not an int")

# Constructor type
uppercase = string_type.constructor { |v| v.upcase }
_upper_result = uppercase.call("hello")

# Chained constructors
# Note: Using explicit blocks instead of &:method for type safety
stripped_upper = string_type.constructor { |v| v.strip }.constructor { |v| v.upcase }

# Fallback
with_fallback = integer_type.fallback(0)
_fallback_result = with_fallback.call("not an int")

# === Array Type ===

# Array with member type
string_array = Dry::Types["array"].of(Dry::Types["string"])
_arr_result = string_array.call(["a", "b", "c"])

# Using Array<> syntax
parametric_array = Dry::Types["array<integer>"]

# === Hash Type ===

# Schema definition
schema = Dry::Types["hash"].schema(
  name: Dry::Types["string"],
  age: Dry::Types["integer"]
)
_schema_result = schema.call(name: "John", age: 30)

# Optional keys (with ?)
schema_optional = Dry::Types["hash"].schema(
  name: Dry::Types["string"],
  age?: Dry::Types["integer"]
)

# Strict schema (rejects unknown keys)
strict_schema = schema.strict
_strict_check = strict_schema.strict?

# Schema with key transform
# Note: Using explicit block instead of &:to_sym for type safety
symbolized = Dry::Types["hash"].with_key_transform { |k| k.to_sym }.schema(
  name: Dry::Types["string"]
)

# Schema iteration
schema.each do |key|
  _key_name = key.name
  _key_required = key.required?
end

# Key access
_has_key = schema.key?(:name)
_key_type = schema.key(:name)

# Merge schemas
merged = schema.merge(Dry::Types["hash"].schema(email: Dry::Types["string"]))

# === Map Type ===

# Homogeneous map
int_to_string = Dry::Types["hash"].map(
  Dry::Types["integer"],
  Dry::Types["string"]
)
_map_result = int_to_string.call({ 1 => "one", 2 => "two" })

_key_type = int_to_string.key_type
_value_type = int_to_string.value_type

# === Any Type ===

any_type = Dry::Types::Any
_any_result = any_type.call("anything")
_any_name = any_type.name

# === Result Class ===

success_result = Dry::Types::Result::Success.new("value")
_success_input = success_result.input
_is_success = success_result.success?
_is_failure = success_result.failure?

failure_result = Dry::Types::Result::Failure.new("bad input", Dry::Types::CoercionError.new("error"))
_fail_input = failure_result.input
_fail_error = failure_result.error
_fail_to_s = failure_result.to_s

# === Constraint Rules ===

# Build rules directly
_rule = Dry::Types.Rule(gt: 0, lt: 100)

# Multiple constraints
bounded = integer_type.constrained(gt: 0, lt: 100)
even_bounded = bounded.constrained(:even)

# === Coercible Types ===

# Coercible types use Kernel methods
_coerced_int = Dry::Types["coercible.integer"].call("42")
_coerced_str = Dry::Types["coercible.string"].call(42)
_coerced_float = Dry::Types["coercible.float"].call("3.14")

# === Params Types (for web params) ===

_params_int = Dry::Types["params.integer"].call("42")
_params_bool = Dry::Types["params.bool"].call("1")
_params_date = Dry::Types["params.date"].call("2024-01-01")

# === JSON Types ===

_json_date = Dry::Types["json.date"].call("2024-01-01")
_json_time = Dry::Types["json.time"].call("2024-01-01T12:00:00Z")

# === Error Handling ===

begin
  Dry::Types["strict.integer"].call("not an int")
rescue Dry::Types::ConstraintError => e
  _error_result = e.result
  _error_input = e.input
  _error_message = e.message
end

begin
  Dry::Types["hash"].schema(name: Dry::Types["string"]).strict.call(name: "John", extra: "field")
rescue Dry::Types::UnknownKeysError => e
  _unknown_keys = e.keys
end

begin
  Dry::Types["hash"].schema(name: Dry::Types["string"]).call({})
rescue Dry::Types::MissingKeyError => e
  _missing_key = e.key
end

# === AST Representation ===

_ast = string_type.to_ast
_ast_no_meta = string_type.to_ast(meta: false)

# === Meta ===

with_meta = string_type.meta(description: "A string value")
_meta = with_meta.meta
_pristine = with_meta.pristine

# === To Proc ===

# Note: The to_proc conversion works at runtime but is hard to type statically
# Using explicit block for type safety
coercible_string = Dry::Types["coercible.string"]
strings = [1, 2, 3].map { |i| coercible_string.call(i) }

# === Constructor Functions ===

# Simple constructor
simple_cons = Dry::Types::Constructor.new(String) { |v| v.to_s.upcase }

# Constructor with fn parameter
explicit_fn = Dry::Types::Constructor.new(String, fn: ->(v) { v.to_s })

# === BuilderMethods (when included in a module) ===

class TypeBuilder
  extend Dry::Types::BuilderMethods
end

_instance_type = TypeBuilder.Instance(String)
_strict_type = TypeBuilder.Strict(Integer)
_value_type = TypeBuilder.Value(42)
_constant_type = TypeBuilder.Constant(:singleton)
_constructor_type = TypeBuilder.Constructor(String) { |v| v.to_s }
_nominal_type = TypeBuilder.Nominal(String)
_interface_type = TypeBuilder.Interface(:call, :to_s)

# === Custom Type Builders ===

# Define a custom builder
Dry::Types.define_builder(:or_nil) do |type|
  type.optional.fallback(nil)
end

# Use custom builder
# nullable_int = integer_type.or_nil

