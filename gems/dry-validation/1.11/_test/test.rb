# frozen_string_literal: true

# Test file for dry-validation RBS validation
# Exercises the public API to verify type definitions
#
# Note: Contract DSL blocks use instance_eval and cannot be statically typed.
# steep:ignore directives wrap those sections.

require "dry-validation"

# === Basic Contract Definition ===

# steep:ignore:start
class UserContract < Dry::Validation::Contract
  params do
    required(:email).filled(:string)
    required(:age).filled(:integer)
  end

  rule(:age) do
    key.failure("must be at least 18") if value < 18
  end
end
# steep:ignore:end

contract = UserContract.new
result = contract.call(email: "test@example.com", age: 21)

_success = result.success?
_failure = result.failure?
_output = result.to_h
_email = result[:email]
_has_age = result.key?(:age)

# === Error Handling ===

bad_result = contract.call(email: "", age: 15)
_is_failure = bad_result.failure?
errors = bad_result.errors
_errors_hash = errors.to_h
_has_error = bad_result.error?(:age)

# === Values Access ===

values = result.values
_val_email = values[:email]
_val_has = values.key?(:email)
_val_hash = values.to_h

# === JSON Contract ===

# steep:ignore:start
class JSONContract < Dry::Validation::Contract
  json do
    required(:id).filled(:integer)
    required(:data).hash do
      required(:type).filled(:string)
    end
  end
end
# steep:ignore:end

json_contract = JSONContract.new
json_result = json_contract.call(id: 1, data: { type: "test" })
_json_valid = json_result.success?

# === Schema Contract ===

# steep:ignore:start
class SchemaContract < Dry::Validation::Contract
  schema do
    required(:name).filled(:string)
    optional(:bio).maybe(:string)
  end
end
# steep:ignore:end

schema_contract = SchemaContract.new
schema_result = schema_contract.call(name: "Test")
_schema_valid = schema_result.success?

# === Multiple Rules ===

# steep:ignore:start
class PasswordContract < Dry::Validation::Contract
  params do
    required(:password).filled(:string)
    required(:password_confirmation).filled(:string)
  end

  rule(:password, :password_confirmation) do
    if values[:password] != values[:password_confirmation]
      key(:password_confirmation).failure("must match password")
    end
  end
end
# steep:ignore:end

pw_contract = PasswordContract.new
pw_result = pw_contract.call(password: "secret", password_confirmation: "secret")
_pw_valid = pw_result.success?

# === Base Errors ===

# steep:ignore:start
class BaseErrorContract < Dry::Validation::Contract
  params do
    required(:terms).filled(:bool)
  end

  rule do
    base.failure("must accept terms") unless values[:terms]
  end
end
# steep:ignore:end

base_contract = BaseErrorContract.new
base_result = base_contract.call(terms: false)
_base_errors = base_result.errors

# === Contract.build Shortcut ===

# steep:ignore:start
quick_contract = Dry::Validation::Contract.build do
  params do
    required(:token).filled(:string)
  end
end
# steep:ignore:end

quick_result = quick_contract.call(token: "abc123")
_quick_valid = quick_result.success?

# === Dry::Validation.Contract Factory ===

# steep:ignore:start
factory_contract = Dry::Validation.Contract do
  params do
    required(:value).filled(:integer)
  end

  rule(:value) do
    key.failure("must be positive") if value <= 0
  end
end
# steep:ignore:end

factory_result = factory_contract.call(value: 10)
_factory_valid = factory_result.success?

# === Result Methods ===

test_result = contract.call(email: "a@b.com", age: 25)

# Pattern matching support
_deconstructed = test_result.deconstruct_keys(nil)

# Context access
_context = test_result.context

# Schema result
_schema_res = test_result.schema_result

# Inspect
_inspect = test_result.inspect

# === MessageSet Methods ===

error_result = contract.call(email: "", age: 5)
message_set = error_result.errors

_empty = message_set.empty?
_to_hash = message_set.to_h

# === Contract Instance Methods ===

_contract_inspect = contract.inspect
_contract_config = contract.config
_contract_macros = contract.macros
_contract_schema = contract.schema
_contract_rules = contract.rules

# === Class Methods ===

_class_config = UserContract.config
_class_macros = UserContract.macros
_class_rules = UserContract.rules

# === Errors ===

begin
  # steep:ignore:start
  class NoSchemaContract < Dry::Validation::Contract
  end
  NoSchemaContract.new
  # steep:ignore:end
rescue Dry::Validation::SchemaMissingError
  # expected
end

# === Rule with each ===

# steep:ignore:start
class ArrayContract < Dry::Validation::Contract
  params do
    required(:numbers).array(:integer)
  end

  rule(:numbers).each do
    key.failure("must be positive") if value <= 0
  end
end
# steep:ignore:end

array_contract = ArrayContract.new
array_result = array_contract.call(numbers: [1, 2, 3])
_array_valid = array_result.success?

# === Result error checks ===

check_result = contract.call(email: "", age: 5)
_has_schema_error = check_result.schema_error?(:email)
_has_rule_error = check_result.rule_error?(:age)
_has_base_rule_error = check_result.base_rule_error?
