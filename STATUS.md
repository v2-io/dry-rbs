# dry-rbs Status

Tracking document for RBS type definition development.

## Completed

### dry-core 1.1 ✓
- **Files:** `dry-core.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Constants, Undefined, ClassAttributes, Memoizable, Equalizer, DescendantsTracker, Cache, ClassBuilder, Deprecations, Extensions
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:** Memoizable requires explicit `extend ClassInterface::Object` in consuming classes for `memoize` method. Equalizer creates a Module that must be included.

### dry-inflector 1.2 ✓
- **Files:** `dry-inflector.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Full public API - pluralize, singularize, camelize, underscore, classify, tableize, humanize, ordinalize, constantize, foreign_key, dasherize, demodulize
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:** Straightforward - just a class with string transformation methods.

### dry-initializer 3.2 ✓
- **Files:** `dry-initializer.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** param, option, DSL module, Config, Definition, Struct base class
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:**
  - `Dry::Initializer[]` returns `Module` (not `Dry::Initializer`)
  - `Dry::Initializer.define { }` block runs in Config context - DSL pattern hard to type statically
  - Test classes need explicit `initialize` signatures since dry-initializer generates them dynamically

### dry-configurable 1.3 ✓
- **Files:** `dry-configurable.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Configurable module (extend/include), ClassMethods, InstanceMethods, Config, Setting, Settings, DSL, Extension, errors
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:**
  - Config uses `method_missing` for dot-notation access (`config.foo`). This can't be statically typed.
  - Use hash-style access (`config[:foo]`) for type-safe code
  - Nested settings work via `config[:database][:host]`

### dry-logic 1.6 ✓
- **Files:** `dry-logic.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Predicates module (50+ predicates), Rule, Rule::Predicate, Result, Operators, Operations (And, Or, Xor, Implication, Negation, Key, Attr, Check, Each, Set), Evaluator, Builder, RuleCompiler
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:**
  - Rule::Interface dynamically generates call/[] methods based on arity - can't be fully typed statically
  - Builder DSL uses instance_eval - block contents can't be typed
  - Rule.build accepts any callable (lambda, Proc, Method) not just _Predicate interface

### dry-monads 1.9 ✓
- **Files:** `dry-monads.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Result (Success/Failure), Maybe (Some/None), Try (Value/Error), Task, Lazy, List, Validated (Valid/Invalid), Do notation, RightBiased modules, Unit, Curry, errors
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:**
  - Generic types `Result[T, E]`, `Maybe[T]`, etc. fully supported
  - Union types from factory methods (e.g., `Try[]`) require type narrowing before calling methods
  - Do notation uses method_missing/instance_eval - block contents can't be typed
  - Methods on base classes enable calls on union types without narrowing for common operations

### dry-types 1.8 ✓
- **Files:** `dry-types.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Type, Builder, Nominal, Constructor, Constrained, Default, Enum, Lax, Sum, Intersection, Implication, Array, Hash, Schema, Map, Result, Module, BuilderMethods, Container, coercions (params, json), Maybe extension, errors
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:**
  - `Dry::Types[]` returns `_TypeWithBuilder` interface combining Type and Builder modules
  - Dynamic type registration (e.g., `Types::String`) can't be statically typed - use `Dry::Types["string"]`
  - Schema uses symbolized keys - pass `::Hash[Symbol, _TypeWithBuilder | Type]` for type hash
  - `&:method` block-pass syntax doesn't type-check; use explicit blocks for type safety
  - `define_builder` callback type is permissive since return types vary by implementation

### dry-struct 1.8 ✓
- **Files:** `dry-struct.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Struct, ClassInterface, Constructor, Sum, Value (deprecated), Hashify, errors
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:**
  - Forward declares `Dry::Types` stubs for standalone RBS validation
  - `Dry.Struct()` factory creates anonymous struct classes
  - DSL blocks (`transform_keys`, `transform_types`) use instance_eval - can't be typed
  - Nested struct attributes via block syntax not type-checkable
  - Uses `untyped` for dynamic type parameters since `Types::String` etc. are created at runtime

### dry-schema 1.14 ✓
- **Files:** `dry-schema.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Processor, Params, JSON, Result, DSL, Macros (Core, DSL, Key, Required, Optional, Value, Filled, Maybe, Hash, Schema, Each, Array), MessageSet, Message, KeyMap, Key, Path, Config, ProcessorSteps, RuleApplier, Types
- **Validated:** `rake validate` + `steep check --strict`
- **Notes:**
  - DSL blocks use `instance_eval` - wrapped with `steep:ignore` directives in tests
  - Schema definition blocks (`Dry::Schema.define { }`) can't be typed statically
  - Nested schema blocks (`.hash { }`, `.array { }`) similarly untypeable
  - All typeable API surface (Result methods, MessageSet, etc.) fully covered
  - Macro chain methods (`.filled`, `.value`, `.maybe`, etc.) properly typed

### dry-validation 1.11 ✓
- **Files:** `dry-validation.rbs`, `_test/test.rb`, `_test/test.rbs`
- **Coverage:** Contract, ClassInterface, Result, Values, Rule, Function, Macro, Evaluator, Failures, Message (extends Schema::Message), MessageSet (extends Schema::MessageSet), Config (extends Schema::Config), Macros module and Container
- **Validated:** `steep check --strict` (standalone RBS validation requires dry-schema dependency)
- **Notes:**
  - Contract DSL blocks (`params { }`, `rule { }`) use instance_eval - wrapped with `steep:ignore` in tests
  - Rule blocks with `key.failure()` and evaluator methods can't be typed statically
  - Extends dry-schema types (Message, MessageSet, Config) for validation-specific behavior
  - Macros system for reusable validation logic
  - `Dry::Validation.Contract { }` and `Contract.build { }` factory methods for inline contracts

## In Progress

(none currently)

## Planned

(all target gems completed)

## Testing Approach

Each gem needs:
1. **`GEM.rbs`** - Library type definitions
2. **`_test/test.rb`** - Ruby code exercising the public API
3. **`_test/test.rbs`** - RBS declarations for test classes

The test.rbs files are crucial for strict mode - they declare how consuming code uses the library's mixins/DSLs.

## Validation Commands

```bash
# RBS syntax validation
rake validate

# Type check with strict diagnostics
bundle exec steep check

# Validate specific gem
rake validate_gem[dry-core]
```

## Known Limitations

1. **DSL blocks** - `instance_eval` and `class_eval` patterns can't be fully typed
2. **Dynamic method generation** - Methods created via `define_method` need manual RBS
3. **Mixin method injection** - `extend`/`include` adding methods requires explicit declarations in consuming class RBS

## Contributing Upstream

When ready to contribute to gem_rbs_collection:
1. Ensure structure matches: `gems/NAME/VERSION/NAME.rbs`
2. Include `_test/` directory with usage examples
3. Run their validation: `bin/test gems/NAME/VERSION`
4. Submit PR following their CONTRIBUTING.md
