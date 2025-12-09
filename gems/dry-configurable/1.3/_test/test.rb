# frozen_string_literal: true

# Test file for dry-configurable RBS validation
# Exercises the public API to verify type definitions
#
# NOTE: Config uses method_missing for dot-notation access (config.foo).
# This can't be statically typed since settings are defined at runtime.
# Use hash-style access (config[:foo]) for type-safe code.

require "dry/configurable"

# === Class-level configuration (extend) ===

class AppConfig
  extend Dry::Configurable

  # Simple settings with defaults
  setting :env, default: :development
  setting :debug, default: false

  # Setting with constructor (transformer)
  setting :port, default: "3000", constructor: ->(v) { v.to_i }

  # Setting with reader (creates accessor method)
  setting :name, default: "MyApp", reader: true

  # Nested settings
  setting :database do
    setting :host, default: "localhost"
    setting :port, default: 5432
    setting :name, default: "myapp_dev"
  end

  # Mutable setting (value can be modified after read)
  setting :features, default: [], mutable: true
end

# Hash-style access (type-safe)
_env = AppConfig.config[:env]
_debug = AppConfig.config[:debug]
_port = AppConfig.config[:port]

# Nested access via hash style
_db_config = AppConfig.config[:database]
_db_port = AppConfig.config[:database][:port]

# Reader method (because reader: true)
_app_name = AppConfig.name

# Get settings collection
_settings = AppConfig.settings
_setting_keys = AppConfig.settings.keys
_has_env = AppConfig.settings.key?(:env)
_env_setting = AppConfig.settings[:env]

# Modify config via hash-style
AppConfig.config[:env] = :production
AppConfig.config[:debug] = true

# Configure with block
AppConfig.configure do |config|
  config[:env] = :test
end

# Update multiple values
AppConfig.config.update(env: :staging, debug: false)

# Check if configured
_is_configured = AppConfig.config.configured?(:env)

# Get values
_values = AppConfig.config.values
_hash = AppConfig.config.to_h

# === Instance-level configuration (include) ===

class Service
  include Dry::Configurable

  setting :adapter, default: :memory
  setting :timeout, default: 30
end

service = Service.new
service.config[:adapter] = :redis
service.config[:timeout] = 60

# Configure instance
service.configure do |config|
  config[:adapter] = :postgres
end

# Finalize (freeze) config
service.finalize!

# With freeze_values option
service2 = Service.new
service2.finalize!(freeze_values: true)

# === Custom Extension ===

# Using Dry.Configurable factory for custom options
class CustomApp
  extend Dry.Configurable(default_undefined: true)

  setting :optional_setting
end

# === Config methods ===

config = AppConfig.config
_pristine = config.pristine
_hash_value = config.hash
_frozen = config.frozen?

# === Settings iteration ===

AppConfig.settings.each do |setting|
  _name = setting.name
  _default = setting.default
  _is_mutable = setting.mutable?
  _is_reader = setting.reader?
end

# === Setting properties ===

if (env_setting = AppConfig.settings[:env])
  _setting_name = env_setting.name
  _setting_default = env_setting.default
  _setting_constructor = env_setting.constructor
  _setting_children = env_setting.children
  _setting_options = env_setting.options
  _cloneable = env_setting.cloneable?
  _value = env_setting.to_value
end
