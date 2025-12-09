# frozen_string_literal: true

require "rake/testtask"
require "pathname"

GEMS_DIR = Pathname.new(__dir__).join("gems")

# List all gems that have RBS definitions
def defined_gems
  GEMS_DIR.children.select(&:directory?).map(&:basename).map(&:to_s).sort
end

# Get version directories for a gem
def gem_versions(gem_name)
  GEMS_DIR.join(gem_name).children.select(&:directory?).map(&:basename).map(&:to_s)
end

desc "List all gems with RBS definitions"
task :list do
  defined_gems.each do |gem_name|
    versions = gem_versions(gem_name).join(", ")
    puts "#{gem_name}: #{versions}"
  end
end

desc "Validate RBS syntax for all gems"
task :validate do
  errors = []

  defined_gems.each do |gem_name|
    gem_versions(gem_name).each do |version|
      dir = GEMS_DIR.join(gem_name, version)
      rbs_files = Dir.glob(dir.join("*.rbs"))

      next if rbs_files.empty?

      puts "Validating #{gem_name} #{version}..."

      # Use rbs validate to check syntax
      cmd = "bundle exec rbs -I #{dir} validate 2>&1"
      output = `#{cmd}`
      status = $?.success?

      unless status
        errors << { gem: gem_name, version: version, output: output }
        puts "  FAILED"
      else
        puts "  OK"
      end
    end
  end

  if errors.any?
    puts "\n=== ERRORS ==="
    errors.each do |err|
      puts "\n#{err[:gem]} #{err[:version]}:"
      puts err[:output]
    end
    exit 1
  else
    puts "\nAll validations passed!"
  end
end

desc "Validate a specific gem: rake validate_gem[dry-core]"
task :validate_gem, [:name] do |_t, args|
  gem_name = args[:name]
  abort "Usage: rake validate_gem[gem-name]" unless gem_name

  gem_versions(gem_name).each do |version|
    dir = GEMS_DIR.join(gem_name, version)
    puts "Validating #{gem_name} #{version}..."

    system("bundle exec rbs -I #{dir} validate")
  end
end

desc "Run Steep type check against actual gem code"
task :steep do
  sh "bundle exec steep check"
end

desc "Generate RBS prototype for a gem method"
task :prototype, [:gem, :class] do |_t, args|
  gem_name = args[:gem]
  class_name = args[:class]

  abort "Usage: rake prototype[gem-name,ClassName]" unless gem_name && class_name

  # Use runtime introspection to generate prototype
  sh "bundle exec rbs prototype runtime -r #{gem_name.tr('-', '/')} #{class_name}"
end

desc "Install dependencies"
task :setup do
  sh "bundle install"
end

Rake::TestTask.new(:test) do |t|
  t.libs << "test"
  t.test_files = FileList["test/**/*_test.rb"]
  t.verbose = true
end

task default: %i[validate]
