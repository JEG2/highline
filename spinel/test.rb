#!/usr/bin/env ruby
# coding: utf-8

# Compiles the scenarios of test/portable with Spinel. They must show the
# same output that they show when they run on CRuby.
#
# Set SPINEL to the path of the compiler if it is not in the PATH, and
# SPINEL_FLAGS to use other flags than the ones for a fast compilation.

require "open3"
require "rbconfig"
require "shellwords"
require "tmpdir"

ROOT = File.expand_path("..", __dir__)
SPINEL = ENV.fetch("SPINEL", "spinel")
FLAGS = Shellwords.split(ENV.fetch("SPINEL_FLAGS", "-O 0"))

def compare(scenario, dir)
  name = File.basename(scenario, ".rb")
  program = File.join(dir, name)
  log, status = Open3.capture2e(SPINEL, "--strict-require", "-I", ROOT,
                                *FLAGS, scenario, "-o", program)
  return "#{name}: does not compile\n#{log}" unless status.success?

  expected, status = Open3.capture2(RbConfig.ruby, "-W0", "-I",
                                    File.join(ROOT, "lib"), scenario)
  return "#{name}: fails on CRuby" unless status.success?

  actual, status = Open3.capture2e(program)
  return "#{name}: exits with #{status.exitstatus}\n#{actual}" unless status.success?
  return if actual == expected

  File.write(File.join(dir, "#{name}.expected"), expected)
  File.write(File.join(dir, "#{name}.actual"), actual)
  diff, = Open3.capture2e("diff", "#{name}.expected", "#{name}.actual",
                          chdir: dir)
  "#{name}: different output\n#{diff}"
end

scenarios = Dir[File.join(ROOT, "test/portable/*.rb")].sort
scenarios.reject! { |file| File.basename(file) == "support.rb" }

failures = Dir.mktmpdir do |dir|
  scenarios.map { |file| Thread.new { compare(file, dir) } }.map(&:value)
end.compact

abort failures.join("\n\n") if failures.any?
puts "#{scenarios.size} programs have the same output on CRuby and Spinel"
