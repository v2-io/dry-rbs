# frozen_string_literal: true

# Test file for dry-struct RBS validation
# Exercises the public API to verify type definitions

require "dry-struct"

# First define a types module
module Types
  include Dry.Types()
end

# === Basic Struct Definition ===

class StructUser < Dry::Struct
  attribute :name, Types::String
  attribute :age, Types::Integer
end

# Create instances
user = StructUser.new(name: "John", age: 30)
_name = user.name
_age = user.age

# Access via brackets
_name2 = user[:name]

# Convert to hash
_hash = user.to_h

# Copy with changes
updated = user.new(age: 31)
_updated_age = updated[:age]  # Use bracket access for type safety

# Inspect
_str = user.inspect

# Pattern matching support
_deconstructed = user.deconstruct_keys(nil)

# === Optional Attributes ===

class UserWithOptional < Dry::Struct
  attribute :name, Types::String
  attribute? :email, Types::String.optional
end

user_no_email = UserWithOptional.new(name: "Jane")
_email = user_no_email[:email]

# === Nested Structs ===

class Address < Dry::Struct
  attribute :city, Types::String
  attribute :country, Types::String
end

class Person < Dry::Struct
  attribute :name, Types::String
  attribute :address, Address
end

person = Person.new(
  name: "Alice",
  address: { city: "Tokyo", country: "Japan" }
)
_city = person.address.city

# === Nested Struct via Block ===

class Company < Dry::Struct
  attribute :name, Types::String

  attribute :headquarters do
    attribute :city, Types::String
    attribute :employees, Types::Integer
  end
end

company = Company.new(
  name: "Acme Corp",
  headquarters: { city: "NYC", employees: 100 }
)
_hq_city = company.headquarters.city

# === attributes_from ===

class UserWithAddress < Dry::Struct
  attribute :name, Types::String
  attributes_from Address
end

user_addr = UserWithAddress.new(name: "Bob", city: "LA", country: "USA")
_country = user_addr.country

# === Multiple Attributes at Once ===

class Product < Dry::Struct
  attributes(
    name: Types::String,
    price: Types::Float
  )
end

product = Product.new(name: "Widget", price: 9.99)
_price = product.price

# === Transform Keys ===

class KeyTransformed < Dry::Struct
  transform_keys { |k| k.to_sym }

  attribute :title, Types::String
end

# Note: transform_keys converts string keys to symbols at runtime,
# but RBS requires symbol keys for type safety
kt = KeyTransformed.new(title: "Hello")
_title = kt.title

# === Transform Types ===

class MetaStruct < Dry::Struct
  transform_types { |t| t.meta(source: :api) }

  attribute :value, Types::String
end

# === Class Methods (from ClassInterface) ===

# Schema access
_schema = StructUser.schema

# Attribute names
_attr_names = StructUser.attribute_names

# Check attribute existence
_has_name = StructUser.has_attribute?(:name)
_has_missing = StructUser.has_attribute?(:missing)

# Type predicates
_is_default = StructUser.default?
_is_constrained = StructUser.constrained?
_is_optional = StructUser.optional?

# Primitive (returns the class itself)
_primitive = StructUser.primitive

# Case equality
_is_user = StructUser === user

# Meta access
_meta = StructUser.meta

# Try coercion
result = StructUser.try(name: "Test", age: 25)
_success = result.success?

# Constructor type
user_constructor = StructUser.constructor { |input| input }
_constructed = user_constructor.call(name: "Via Constructor", age: 40)

# to_proc for mapping
users_data = [{ name: "A", age: 1 }, { name: "B", age: 2 }]
_users = users_data.map { |data| StructUser.new(data) }

# to_ast
_ast = StructUser.to_ast
_ast_no_meta = StructUser.to_ast(meta: false)

# === Dry.Struct Factory ===

# Create anonymous struct class
AnonymousStruct = Dry.Struct(
  id: Types::Integer,
  label: Types::String
)

anon = AnonymousStruct.new(id: 1, label: "test")
_id = anon[:id]

# With block - the block is evaluated in class context
# Note: block content can't be type-checked (instance_eval/class_eval pattern)
ConfiguredStruct = Dry.Struct(value: Types::String)
# In actual usage: Dry.Struct(value: Types::String) { transform_keys(&:to_sym) }

# === Sum Types ===

class Cat < Dry::Struct
  attribute :name, Types::String
  attribute :meows, Types::Bool
end

class Dog < Dry::Struct
  attribute :name, Types::String
  attribute :barks, Types::Bool
end

# Sum of two structs
PetType = Cat | Dog
_pet = PetType.call(name: "Fluffy", meows: true)

# === Constructor ===

custom_constructor = StructUser.constructor { |input|
  input.merge(name: input[:name].upcase)
}
upcased = custom_constructor.call(name: "lowercase", age: 20)
_upcased_name = upcased.name

# === Error Handling ===

begin
  StructUser.new(name: 123, age: "not an int")
rescue Dry::Struct::Error => e
  _error_message = e.message
end

begin
  user[:missing_attr]
rescue Dry::Struct::MissingAttributeError => e
  _missing_msg = e.message
end

# === Value (deprecated, deeply frozen) ===

# Note: Dry::Struct::Value is deprecated
# class FrozenData < Dry::Struct::Value
#   attribute :data, Types::String
# end

# === Struct as Type ===

# Structs can be used as types in other structs
class Container < Dry::Struct
  attribute :user, StructUser
end

container = Container.new(user: { name: "Nested", age: 99 })
_nested_user = container.user

# Structs can also be used in arrays
class Team < Dry::Struct
  attribute :name, Types::String
  attribute :members, Types::Array.of(User)
end

team = Team.new(
  name: "Dev Team",
  members: [
    { name: "Dev1", age: 25 },
    { name: "Dev2", age: 30 }
  ]
)
_first_member = team.members.first

