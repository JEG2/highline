# encoding: utf-8

require "rake/testtask"
require "bundler/gem_tasks"

task default: [:test]

Rake::TestTask.new do |test|
  test.libs       = %w[lib test]
  test.verbose    = true
  test.warning    = true
  test.test_files = FileList["test/test*.rb"]
end

desc "Run some interactive acceptance tests"
task :acceptance do
  load "test/acceptance/acceptance.rb"
end

namespace :mruby do
  desc "Build mruby (from MRUBY_ROOT) with HighLine and test it"
  task :test do
    ruby "mruby/test.rb"
  end
end

namespace :spinel do
  desc "Update the files generated for Spinel"
  task :generate do
    ruby "spinel/generate.rb"
  end

  desc "Compile the portable scenarios with Spinel and compare them to CRuby"
  task :test do
    ruby "spinel/test.rb"
  end
end
