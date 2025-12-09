# dry-rbs

RBS type definitions for the [dry-rb](https://dry-rb.org/) ecosystem.

## Status

This is a work-in-progress effort to create comprehensive RBS type definitions
for dry-rb gems. The goal is to enable static type checking with Steep for
projects using dry-rb, and eventually contribute these definitions upstream
to [gem_rbs_collection](https://github.com/ruby/gem_rbs_collection).

**Note:** gem_rbs_collection currently has no dry-rb type definitions at all.
This project aims to fill that gap.

## Covered Gems

| Gem | Version | Status | Notes |
|-----|---------|--------|-------|
| dry-core | 1.1 | **Working** | Constants, ClassAttributes, Memoizable, Equalizer |
| dry-inflector | 1.2 | **Working** | String inflections (pluralize, camelize, etc.) |
| dry-initializer | 3.2 | **Working** | Attribute DSL (param, option) |
| dry-configurable | 1.3 | Planned | Configuration DSL |
| dry-logic | 1.6 | Planned | Predicate logic |
| dry-types | 1.8 | Planned | Type system (complex - metaprogramming heavy) |
| dry-struct | 1.8 | Planned | Immutable structs |
| dry-monads | 1.9 | Planned | Monads (Result, Maybe, Try, etc.) |
| dry-schema | 1.14 | Planned | Schema validation |
| dry-validation | 1.11 | Planned | Validation contracts |

## Dependency Graph

Build order (each tier depends only on previous tiers):

```
Tier 0 (no dry deps):  dry-core, dry-inflector, dry-initializer
Tier 1:                dry-configurable, dry-logic
Tier 2:                dry-types, dry-monads
Tier 3:                dry-struct, dry-schema
Tier 4:                dry-validation
```

## Structure

This repository mirrors the structure of gem_rbs_collection for easy
contribution later:

```
dry-rbs/
├── Gemfile              # All dry-rb gems as dev dependencies
├── Steepfile            # Type checking configuration
├── Rakefile             # Validation tasks
└── gems/
    └── dry-core/
        └── 1.1/
            ├── dry-core.rbs   # Type definitions
            └── _test/
                └── test.rb    # API usage tests for validation
```

## Development

```bash
# Setup
bundle install

# List defined gems
rake list

# Validate all RBS syntax
rake validate

# Validate specific gem
rake validate_gem[dry-core]

# Type-check test files against RBS (the real test)
bundle exec steep check

# Generate RBS prototype from runtime
rake prototype[dry-core,Dry::Core::Equalizer]
```

## Workflow for Adding New Gems

1. **Read the gem source** - Understand the public API surface
2. **Create the RBS file** - `gems/GEM_NAME/VERSION/GEM_NAME.rbs`
3. **Create test file** - `gems/GEM_NAME/VERSION/_test/test.rb` exercising the API
4. **Validate syntax** - `rake validate_gem[GEM_NAME]`
5. **Type check** - `bundle exec steep check` (add target to Steepfile first)
6. **Iterate** - Fix mismatches between RBS and actual behavior

## Using in Your Project

Add this as a local source in your project's `rbs_collection.yaml`:

```yaml
sources:
  - type: git
    name: ruby/gem_rbs_collection
    remote: https://github.com/ruby/gem_rbs_collection.git
    revision: main
    repo_dir: gems

  - type: local
    path: /path/to/dry-rbs/gems

path: .gem_rbs_collection
```

Then run `rbs collection install`.

## Contributing

These definitions are being developed with the intention of contributing
to gem_rbs_collection. Contributions welcome!

When contributing:
- Follow [gem_rbs_collection conventions](https://github.com/ruby/gem_rbs_collection/blob/main/docs/CONTRIBUTING.md)
- Include `_test` files that exercise the typed API
- Run `rake validate` and `steep check` before submitting

## License

MIT (same as dry-rb gems)
