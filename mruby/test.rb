#!/usr/bin/env ruby
# coding: utf-8

# Builds mruby with HighLine, runs the tests of the mrbgem and the scenarios
# of test/portable. The scenarios must show the same output that they show
# on CRuby.
#
# Set MRUBY_ROOT to a copy of the source code of mruby.

require "etc"
require "fileutils"
require "open3"
require "tmpdir"
require_relative "strip_requires"

ROOT = File.expand_path("..", __dir__)
PORTABLE = File.join(ROOT, "test/portable")
MRUBY_ROOT = ENV.fetch("MRUBY_ROOT") do
  abort "Set MRUBY_ROOT to a copy of the source code of mruby"
end

def build
  env = { "MRUBY_CONFIG" => File.join(__dir__, "build_config.rb") }
  log, status = Open3.capture2e(env, "rake", "-m", "-j#{Etc.nprocessors}",
                                "all", "test", chdir: MRUBY_ROOT)
  puts log.lines.grep(/^\s*(Total|OK|KO|Crash|Skip): +\d/)
  abort log unless status.success?
end

# mruby has no require, so the scenarios are copied without it.
def copy_scenarios(dir)
  Dir[File.join(PORTABLE, "*.rb")].each do |file|
    source = File.read(file).gsub(HighLineMrbgem::REQUIRE, "")
    File.write(File.join(dir, File.basename(file)), source)
  end
end

def compare(expected, dir)
  scenario = File.basename(expected, ".expected")
  actual, status = Open3.capture2e(File.join(MRUBY_ROOT, "bin/mruby"),
                                   "-r", File.join(dir, "support.rb"),
                                   File.join(dir, scenario))
  return "#{scenario}: exits with #{status.exitstatus}\n#{actual}" unless status.success?
  return if actual == File.read(expected)

  diff, = Open3.capture2e("diff", expected, "-", stdin_data: actual)
  "#{scenario}: different output\n#{diff}"
end

build
expected = Dir[File.join(PORTABLE, "*.expected")].sort
failures = Dir.mktmpdir do |dir|
  copy_scenarios(dir)
  expected.map { |file| compare(file, dir) }.compact
end

abort failures.join("\n\n") if failures.any?
puts "#{expected.size} programs have the same output on CRuby and mruby"
