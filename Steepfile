# Steepfile for dry-rbs
#
# This validates our RBS definitions against actual gem usage.
# Each gem's _test directory contains Ruby code exercising the API.

D = Steep::Diagnostic

# Validate dry-core RBS
target :dry_core do
  check "gems/dry-core/1.1/_test"
  signature "gems/dry-core/1.1"
  signature "gems/dry-core/1.1/_test"  # Test class declarations

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-inflector RBS
target :dry_inflector do
  check "gems/dry-inflector/1.2/_test"
  signature "gems/dry-inflector/1.2"
  signature "gems/dry-inflector/1.2/_test"

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-initializer RBS
target :dry_initializer do
  check "gems/dry-initializer/3.2/_test"
  signature "gems/dry-initializer/3.2"
  signature "gems/dry-initializer/3.2/_test"

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-configurable RBS (depends on dry-core)
target :dry_configurable do
  check "gems/dry-configurable/1.3/_test"
  signature "gems/dry-configurable/1.3"
  signature "gems/dry-configurable/1.3/_test"
  signature "gems/dry-core/1.1"  # dependency

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-logic RBS (depends on dry-core)
target :dry_logic do
  check "gems/dry-logic/1.6/_test"
  signature "gems/dry-logic/1.6"
  signature "gems/dry-logic/1.6/_test"
  signature "gems/dry-core/1.1"  # dependency

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-monads RBS (depends on dry-core)
target :dry_monads do
  check "gems/dry-monads/1.9/_test"
  signature "gems/dry-monads/1.9"
  signature "gems/dry-monads/1.9/_test"
  signature "gems/dry-core/1.1"  # dependency

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-types RBS (depends on dry-core, dry-logic)
target :dry_types do
  check "gems/dry-types/1.8/_test"
  signature "gems/dry-types/1.8"
  signature "gems/dry-types/1.8/_test"
  signature "gems/dry-core/1.1"   # dependency
  signature "gems/dry-logic/1.6"  # dependency
  signature "gems/dry-monads/1.9" # optional dependency (for Maybe extension)

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-struct RBS (depends on dry-types, dry-core)
target :dry_struct do
  check "gems/dry-struct/1.8/_test"
  signature "gems/dry-struct/1.8"
  signature "gems/dry-struct/1.8/_test"
  signature "gems/dry-types/1.8"  # dependency
  signature "gems/dry-core/1.1"   # dependency
  signature "gems/dry-logic/1.6"  # transitive dependency

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-schema RBS (depends on dry-types, dry-logic, dry-configurable, dry-initializer)
target :dry_schema do
  check "gems/dry-schema/1.14/_test"
  signature "gems/dry-schema/1.14"
  signature "gems/dry-schema/1.14/_test"
  signature "gems/dry-types/1.8"        # dependency
  signature "gems/dry-logic/1.6"        # dependency
  signature "gems/dry-configurable/1.3" # dependency
  signature "gems/dry-initializer/3.2"  # dependency
  signature "gems/dry-core/1.1"         # transitive dependency

  configure_code_diagnostics(D::Ruby.strict)
end

# Validate dry-validation RBS (depends on dry-schema)
target :dry_validation do
  check "gems/dry-validation/1.11/_test"
  signature "gems/dry-validation/1.11"
  signature "gems/dry-validation/1.11/_test"
  signature "gems/dry-schema/1.14"       # dependency
  signature "gems/dry-types/1.8"         # transitive dependency
  signature "gems/dry-logic/1.6"         # transitive dependency
  signature "gems/dry-configurable/1.3"  # transitive dependency
  signature "gems/dry-initializer/3.2"   # transitive dependency
  signature "gems/dry-core/1.1"          # transitive dependency

  configure_code_diagnostics(D::Ruby.strict)
end
