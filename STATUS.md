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

## In Progress

(none currently)

## Planned

### Tier 1 (depend on dry-core)

#### dry-logic 1.6
- **Depends on:** dry-core
- **Complexity:** Medium-High
- **Key features:** Predicates, operations (and/or/xor), rules, results
- **Challenge:** Composable predicate system, many small classes

### Tier 2

#### dry-types 1.8
- **Depends on:** dry-core, dry-inflector, dry-logic
- **Complexity:** HIGH
- **Key features:** Type definitions, constraints, coercions, sum types, maybe types
- **Challenge:** Heavy metaprogramming, dynamic class generation, type algebra
- **Notes:** This is the big one. Types like `Types::String`, `Types::Coercible::Integer`, etc. are generated dynamically. May need creative RBS approaches.

#### dry-monads 1.9
- **Depends on:** dry-core
- **Complexity:** Medium-High
- **Key features:** Result (Success/Failure), Maybe (Some/None), Try, List, Task
- **Challenge:** Generic types, do-notation DSL, type-safe chaining
- **Notes:** Good candidate for parametric RBS types

### Tier 3

#### dry-struct 1.8
- **Depends on:** dry-types, dry-core
- **Complexity:** Medium
- **Key features:** Immutable structs with typed attributes
- **Challenge:** Attribute DSL, inheritance, schema

#### dry-schema 1.14
- **Depends on:** dry-types, dry-logic, dry-configurable, dry-initializer
- **Complexity:** High
- **Key features:** Schema DSL, nested schemas, validation rules
- **Challenge:** Complex DSL, rule composition

### Tier 4

#### dry-validation 1.11
- **Depends on:** dry-schema
- **Complexity:** High
- **Key features:** Contracts, custom rules, i18n messages
- **Challenge:** Builds on dry-schema, adds contract layer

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
