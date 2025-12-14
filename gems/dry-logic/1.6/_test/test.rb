# frozen_string_literal: true

# Test file for dry-logic RBS validation
# Exercises the public API to verify type definitions
#
# NOTE: Rule::Interface dynamically generates call/[] methods based on arity.
# This metaprogramming can't be fully typed statically.

require "dry/logic"

# === Predicates ===

# Direct predicate calls
_is_str = Dry::Logic::Predicates.str?("hello")
_is_int = Dry::Logic::Predicates.int?(42)
_is_nil = Dry::Logic::Predicates.nil?(nil)
_is_empty = Dry::Logic::Predicates.empty?([])
_is_filled = Dry::Logic::Predicates.filled?("content")

# Numeric predicates
_is_gt = Dry::Logic::Predicates.gt?(10, 15)
_is_lt = Dry::Logic::Predicates.lt?(10, 5)
_is_gteq = Dry::Logic::Predicates.gteq?(10, 10)
_is_lteq = Dry::Logic::Predicates.lteq?(10, 10)

# Size predicates
_size_exact = Dry::Logic::Predicates.size?(3, "abc")
_size_range = Dry::Logic::Predicates.size?(1..5, "abc")
_min_size = Dry::Logic::Predicates.min_size?(2, "abc")
_max_size = Dry::Logic::Predicates.max_size?(10, "abc")

# Inclusion predicates
_included = Dry::Logic::Predicates.included_in?([1, 2, 3], 2)
_excluded = Dry::Logic::Predicates.excluded_from?([1, 2, 3], 4)
_includes = Dry::Logic::Predicates.includes?(2, [1, 2, 3])

# Format predicates
_format = Dry::Logic::Predicates.format?(/\A\d+\z/, "123")
_uuid = Dry::Logic::Predicates.uuid_v4?("550e8400-e29b-41d4-a716-446655440000")

# Method lookup
_gt_method = Dry::Logic::Predicates[:gt?]

# === Rules ===

# Create rule from lambda
positive_rule = Dry::Logic.Rule(->(v) { v > 0 })

if positive_rule
  # Apply rule
  result = positive_rule.call(5)
  _success = result.success?
  _failure = result.failure?
  _type = result.type

  # Shorthand evaluation
  _bool_result = positive_rule[5]

  # Rule properties
  _rule_type = positive_rule.type
  _rule_id = positive_rule.id
  _rule_arity = positive_rule.arity
  _rule_args = positive_rule.args
  _rule_params = positive_rule.parameters

  # Curry arguments
  curried = positive_rule.curry(10)
  _curried_args = curried.args

  # Generate AST
  _ast = positive_rule.ast
  _ast_with_input = positive_rule.ast(5)
end

# Create rule from block
block_rule = Dry::Logic.Rule { |v| v.is_a?(String) }

# === Rule::Predicate ===

# Build predicate rule from lambda (type-safe approach)
# NOTE: Rule::Predicate.build accepts Method objects at runtime, but
# the _Predicate interface is simpler. Use lambdas for type safety.
gt_lambda = ->(num, input) { input > num }
gt_predicate = Dry::Logic::Rule::Predicate.build(gt_lambda)
curried_gt = gt_predicate.curry(10)

# Rule properties (available on Rule base class)
_pred_type = curried_gt.type
_pred_ast = curried_gt.ast

# === Result ===

# Success singleton
success_result = Dry::Logic::Result::SUCCESS
_is_success = success_result.success?
_is_failure = success_result.failure?

# Regular result
failure_result = Dry::Logic::Result.new(false, :my_rule) { [:predicate, [:gt?, [[:num, 10], [:input, 5]]]] }
_result_success = failure_result.success?
_result_failure = failure_result.failure?
_result_type = failure_result.type
_result_id = failure_result.id
_result_ast = failure_result.ast
_result_to_ast = failure_result.to_ast
_result_str = failure_result.to_s

# === Operators (composition) ===

if positive_rule && block_rule
  # Using method names
  and_rule = positive_rule.and(block_rule)
  or_rule = positive_rule.or(block_rule)
  xor_rule = positive_rule.xor(block_rule)
  then_rule = positive_rule.then(block_rule)

  # Using operators
  _and_op = positive_rule & block_rule
  _or_op = positive_rule | block_rule
  _xor_op = positive_rule ^ block_rule
  _then_op = positive_rule > block_rule
end

# === Operations ===

# Use lambdas for type-safe rule building
str_lambda = ->(input) { input.is_a?(String) }
filled_lambda = ->(input) { !input.nil? && (!input.respond_to?(:empty?) || !input.empty?) }

rule1 = Dry::Logic::Rule::Predicate.build(str_lambda)
rule2 = Dry::Logic::Rule::Predicate.build(filled_lambda)

# And operation
and_op = Dry::Logic::Operations::And.new(rule1, rule2)
_and_type = and_op.type
_and_result = and_op.call("hello")
_and_bool = and_op["hello"]
_and_hints = and_op.hints

# Or operation
or_op = Dry::Logic::Operations::Or.new(rule1, rule2)
_or_type = or_op.type
_or_result = or_op.call("hello")
_or_bool = or_op["hello"]

# Xor operation
xor_op = Dry::Logic::Operations::Xor.new(rule1, rule2)
_xor_type = xor_op.type

# Implication operation
impl_op = Dry::Logic::Operations::Implication.new(rule1, rule2)
_impl_type = impl_op.type
_impl_operator = impl_op.operator

# Negation operation
neg_op = Dry::Logic::Operations::Negation.new(rule1)
_neg_type = neg_op.type
_neg_result = neg_op.call(123)
_neg_bool = neg_op[123]

# Binary operation properties
_binary_left = and_op.left
_binary_right = and_op.right
_binary_str = and_op.to_s

# Unary operation properties
_unary_rule = neg_op.rule
_unary_str = neg_op.to_s

# Abstract operation properties
_op_rules = and_op.rules
_op_options = and_op.options
_op_id = and_op.id
_op_ast = and_op.ast
_op_to_ast = and_op.to_ast

# Curry and with
curried_op = and_op.curry
new_op = and_op.with(id: :my_and)

# === Key/Attr Operations ===

str_rule = Dry::Logic::Rule::Predicate.build(str_lambda)

# Key operation - access hash key
key_op = Dry::Logic::Operations::Key.new(str_rule, name: :name)
_key_type = key_op.type
_key_path = key_op.path
_key_result = key_op.call({ name: "John" })
_key_bool = key_op[{ name: "John" }]
_key_ast = key_op.ast
_key_str = key_op.to_s

# Attr operation - access object attribute
attr_op = Dry::Logic::Operations::Attr.new(str_rule, name: :name)
_attr_type = attr_op.type

# Check operation - multi-key validation
eql_lambda = ->(left, right) { left.eql?(right) }
eql_rule = Dry::Logic::Rule::Predicate.build(eql_lambda)
check_op = Dry::Logic::Operations::Check.new(eql_rule, keys: [:password, :password_confirmation])
_check_type = check_op.type
_check_result = check_op.call({ password: "secret", password_confirmation: "secret" })

# Each operation - validate array elements
each_op = Dry::Logic::Operations::Each.new(str_rule)
_each_type = each_op.type
_each_result = each_op.call(["a", "b", "c"])
_each_bool = each_op[["a", "b", "c"]]

# Set operation - all rules must pass
set_op = Dry::Logic::Operations::Set.new(rule1, rule2)
_set_type = set_op.type
_set_result = set_op.call("hello")
_set_bool = set_op["hello"]
_set_ast = set_op.ast
_set_str = set_op.to_s

# === Evaluator ===

# Key evaluator
key_eval = Dry::Logic::Evaluator::Key.new(:name)
_key_val = key_eval.call({ name: "John" })
_key_val2 = key_eval[{ name: "John" }]
_key_path = key_eval.path

# Attr evaluator
attr_eval = Dry::Logic::Evaluator::Attr.new(:length)
_attr_val = attr_eval.call("hello")

# Set evaluator
set_eval = Dry::Logic::Evaluator::Set.new([:a, :b])
_set_vals = set_eval.call({ a: 1, b: 2 })

# === Builder DSL ===
#
# NOTE: The Builder DSL uses instance_eval which can't be statically typed.
# The methods (str?, filled?, negation, etc.) are dynamically defined on
# Builder::Context at runtime. We skip testing the DSL block contents
# and instead verify the Builder module's interface.

# Verify Builder module exists and has expected methods
_builder_module = Dry::Logic::Builder
_context_class = Dry::Logic::Builder::Context
_context_instance = Dry::Logic::Builder::Context.instance

# === RuleCompiler ===

compiler = Dry::Logic::RuleCompiler.new(Dry::Logic::Predicates)
_compiler_predicates = compiler.predicates

# Compile AST
ast = [[:predicate, [:str?, [[:input, "hello"]]]]]
compiled = compiler.call(ast)
_first_rule = compiled.first
