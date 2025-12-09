# Steepfile for dry-rbs
#
# This validates our RBS definitions against actual gem usage.
# Each gem's _test directory contains Ruby code exercising the API.

D = Steep::Diagnostic

# Validate dry-core RBS
target :dry_core do
  check "gems/dry-core/1.1/_test"
  signature "gems/dry-core/1.1"

  # We expect some gaps during development
  configure_code_diagnostics(D::Ruby.lenient)
end

# Validate dry-inflector RBS
target :dry_inflector do
  check "gems/dry-inflector/1.2/_test"
  signature "gems/dry-inflector/1.2"

  configure_code_diagnostics(D::Ruby.lenient)
end

# Validate dry-initializer RBS
target :dry_initializer do
  check "gems/dry-initializer/3.2/_test"
  signature "gems/dry-initializer/3.2"

  configure_code_diagnostics(D::Ruby.lenient)
end
