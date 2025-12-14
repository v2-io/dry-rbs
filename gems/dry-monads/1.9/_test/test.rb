# frozen_string_literal: true

# Test file for dry-monads RBS validation
# Exercises the public API to verify type definitions

require "dry/monads"

# === Result monad ===

# Constructors
success = Dry::Monads::Success(42)
failure = Dry::Monads::Failure(:error)

# Success operations
_val = success.value!
_bound = success.bind { |x| x * 2 }
_mapped = success.fmap { |x| x + 1 }
_teed = success.tee { |x| puts x }
_or_result = success.or { 0 }
_value_or = success.value_or(0)
_is_success = success.success?
_is_failure = success.failure?
_to_s = success.to_s

# Failure operations
_fail_or = failure.or { :default }
_fail_or_fmap = failure.or_fmap { :recovered }
_fail_value_or = failure.value_or(:default)
_fail_trace = failure.trace
_flipped = failure.flip

# Result class methods
_pure = Dry::Monads::Result.pure(42)

# Pattern matching support
_deconstructed = success.deconstruct
_deconstructed_keys = success.deconstruct_keys([:value])

# Conversions
_to_maybe = success.to_maybe
_to_validated = success.to_validated

# Either combinator
_either_success = success.either(->(x) { x * 2 }, ->(e) { e.to_s })
_either_failure = failure.either(->(x) { x * 2 }, ->(e) { e.to_s })

# === Maybe monad ===

some = Dry::Monads::Some(42)
none = Dry::Monads::None()

# Some operations
_some_val = some.value!
_some_bound = some.bind { |x| x * 2 }
_some_mapped = some.fmap { |x| x + 1 }
_some_maybe = some.maybe { |x| x.even? ? nil : x }
_some_filter = some.filter { |x| x > 0 }
_some_or = some.or { 0 }
_some_value_or = some.value_or(0)
_is_some = some.some?
_is_none = some.none?
_some_to_s = some.to_s

# None operations
_none_or = none.or { 0 }
_none_or_fmap = none.or_fmap { 99 }
_none_value_or = none.value_or(0)
# NOTE: filter on None returns self (None) - block is never called
_none_filter = none.filter
_none_to_s = none.to_s

# Maybe class methods
_coerced = Dry::Monads::Maybe.coerce(nil)
_coerced_some = Dry::Monads::Maybe.coerce(42)
_pure_maybe = Dry::Monads::Maybe.pure(42)

# None singleton
_none_instance = Dry::Monads::Maybe::None.instance

# Conversions
_some_to_result = some.to_result(:not_found)
_none_to_result = none.to_result(:not_found)

# Hash utilities
hash_with_maybes = { a: Dry::Monads::Some(1), b: Dry::Monads::Some(2) }
_all_result = Dry::Monads::Maybe::Hash.all(hash_with_maybes)
_filtered = Dry::Monads::Maybe::Hash.filter(hash_with_maybes)

# === Try monad ===

# Using Try with block
try_success = Dry::Monads::Try[StandardError] { 42 }

# Try class methods
_try_pure = Dry::Monads::Try.pure(42)
_try_run = Dry::Monads::Try.run([StandardError], -> { 42 })

# Try::Value operations (use explicit Value for type safety)
try_value = Dry::Monads::Try::Value.new([StandardError], 42)
_try_val = try_value.value!
_try_bound = try_value.bind { |x| x * 2 }
_try_mapped = try_value.fmap { |x| x + 1 }
_try_catchable = try_value.catchable

# Try::Error operations
try_error_val = Dry::Monads::Try::Error.new(StandardError.new("error"))
_error_exception = try_error_val.exception
_error_or = try_error_val.or { 0 }
_error_fmap = try_error_val.fmap { |x| x }  # returns self

# Union type from Try[] - methods require narrowing
try_union = Dry::Monads::Try[StandardError] { 42 }
_union_value = try_union.value?
_union_error = try_union.error?

# Conversions
_try_to_result = try_success.to_result
_try_to_maybe = try_success.to_maybe

# === Validated monad ===

valid = Dry::Monads::Valid(42)
invalid = Dry::Monads::Invalid([:error])

# Valid operations
_valid_val = valid.value!
_valid_mapped = valid.fmap { |x| x + 1 }
_valid_applied = valid.apply(Dry::Monads::Valid(10))
_valid_or = valid.or { :default }
_valid_to_s = valid.to_s

# Invalid operations
_invalid_error = invalid.error
_invalid_trace = invalid.trace
_invalid_alt_mapped = invalid.alt_map { |e| e.map(&:to_s) }
_invalid_or = invalid.or { Dry::Monads::Valid(0) }

# Validated class methods
_validated_pure = Dry::Monads::Validated.pure(42)

# Conversions
_valid_to_result = valid.to_result
_valid_to_maybe = valid.to_maybe
_invalid_to_result = invalid.to_result
_invalid_to_maybe = invalid.to_maybe

# === List monad ===

list = Dry::Monads::List[1, 2, 3]

# List operations
_list_val = list.value
_list_bound = list.bind { |x| [x, x * 2] }
_list_mapped = list.fmap { |x| x + 1 }
_list_first = list.first
_list_last = list.last
_list_head = list.head
_list_tail = list.tail
_list_empty = list.empty?
_list_size = list.size
_list_reversed = list.reverse
_list_sorted = list.sort
_list_filtered = list.filter { |x| x > 1 }
_list_folded = list.fold_left(0) { |acc, x| acc + x }
_list_to_a = list.to_a
_list_to_s = list.to_s

# List concatenation
_list_concat = list + Dry::Monads::List[4, 5]

# List class methods
_list_coerced = Dry::Monads::List.coerce([1, 2, 3])
_list_pure = Dry::Monads::List.pure(42)

# Empty list
_empty_list = Dry::Monads::List::EMPTY

# Typed list builders
_result_list = Dry::Monads::List::Result[Dry::Monads::Success(1), Dry::Monads::Success(2)]
_maybe_list = Dry::Monads::List::Maybe[Dry::Monads::Some(1), Dry::Monads::Some(2)]

# === Task monad ===

task = Dry::Monads::Task.pure(42)

# Task operations
_task_val = task.value!
_task_mapped = task.fmap { |x| x + 1 }
_task_bound = task.bind { |x| Dry::Monads::Task.pure(x * 2) }
_task_waited = task.wait
_task_complete = task.complete?
_task_to_s = task.to_s

# Task class methods
_task_failed = Dry::Monads::Task.failed(StandardError.new("error"))

# Conversions
_task_to_result = task.to_result
_task_to_maybe = task.to_maybe

# === Lazy monad ===

lazy = Dry::Monads::Lazy.new { 42 }

# Lazy operations
_lazy_forced = lazy.force
_lazy_val = lazy.value!
_lazy_evaluated = lazy.evaluated?
_lazy_to_s = lazy.to_s

# === Do notation ===

# Do module exists
_do_module = Dry::Monads::Do

# Do.for creates a module
_do_for_module = Dry::Monads::Do.for(:call)

# === Unit ===

unit = Dry::Monads::Unit
_unit_to_s = unit.to_s
_unit_inspect = unit.inspect

# === Errors ===

begin
  Dry::Monads::Failure(:error).value!
rescue Dry::Monads::UnwrapError => e
  _unwrap_receiver = e.receiver
end

# === Cherry-picking monads ===

# Dry::Monads[:result, :maybe] returns a module
_mixin = Dry::Monads[:result, :maybe]

# === Mixin usage ===

# NOTE: TestService shows mixin usage but the complex return type
# (union of Success and Failure with different type params) is hard to type.
# In practice, use `untyped` or simpler return types.

class TestService
  include Dry::Monads::Result::Mixin
  include Dry::Monads::Maybe::Mixin

  def call(value)
    return Failure(:invalid) if value.nil?

    # Use explicit Some constructor for type safety
    some = Dry::Monads::Maybe::Some.new(value)
    some.fmap { |v| v * 2 }.to_result(:not_found)
  end
end

service = TestService.new
_service_result = service.call(21)
