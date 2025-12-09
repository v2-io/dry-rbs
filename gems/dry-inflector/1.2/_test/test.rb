# frozen_string_literal: true

# Test file for dry-inflector RBS validation
# This exercises the public API to verify our type definitions

require "dry/inflector"

# === Basic Inflector ===

inflector = Dry::Inflector.new

# Pluralization
_books = inflector.pluralize("book")
_books_sym = inflector.pluralize(:book)
_money = inflector.pluralize("money")  # uncountable

# Singularization
_book = inflector.singularize("books")
_book_sym = inflector.singularize(:books)

# CamelCase conversion
_data_mapper = inflector.camelize("data_mapper")
_upper = inflector.camelize_upper("data_mapper")
_lower = inflector.camelize_lower("data_mapper")

# With namespace
_namespaced = inflector.camelize("dry/inflector")  # => "Dry::Inflector"

# Underscore (snake_case)
_snake = inflector.underscore("DataMapper")
_snake2 = inflector.underscore("Dry::Inflector")

# Classify (table name to class name)
_class_name = inflector.classify("books")
_class_name2 = inflector.classify("admin_users")

# Tableize (class name to table name)
_table = inflector.tableize("Book")
_table2 = inflector.tableize("AdminUser")

# Dasherize
_dashed = inflector.dasherize("dry_inflector")

# Demodulize (remove namespace)
_demod = inflector.demodulize("Dry::Inflector")  # => "Inflector"

# Humanize
_human = inflector.humanize("author_id")  # => "Author"
_human2 = inflector.humanize("dry_inflector")

# Foreign key
_fk = inflector.foreign_key("Message")  # => "message_id"

# Ordinalize
_first = inflector.ordinalize(1)   # => "1st"
_second = inflector.ordinalize(2)  # => "2nd"
_third = inflector.ordinalize(3)   # => "3rd"
_tenth = inflector.ordinalize(10)  # => "10th"

# Constantize
_module = inflector.constantize("Dry::Inflector")

# Uncountable check
_is_uncountable = inflector.uncountable?("money")

# String representations
_str = inflector.to_s
_inspect = inflector.inspect

# === Custom Inflector ===

custom = Dry::Inflector.new do |i|
  i.plural "virus", "viruses"
  i.singular "thieves", "thief"
  i.uncountable "equipment", "information"
  i.human "ssl_error", "SSL Error"
  i.acronym "SSL", "HTTP", "API"
end

_viruses = custom.pluralize("virus")
_thief = custom.singularize("thieves")
_equipment = custom.pluralize("equipment")  # stays same
