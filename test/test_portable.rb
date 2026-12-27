#!/usr/bin/env ruby
# coding: utf-8

require "test_helper"
require "open3"
require "rbconfig"

# Runs the scenarios that are shared with the other Ruby implementations
# and compares their output to the *.expected files.
class TestPortable < Minitest::Test
  LIB = File.expand_path("../lib", __dir__)

  Dir[File.expand_path("portable/*.rb.expected", __dir__)].each do |expected|
    scenario = expected.sub(/\.expected\z/, "")

    define_method("test_#{File.basename(scenario, '.rb')}") do
      output, = Open3.capture2(RbConfig.ruby, "-W0", "-I", LIB, scenario,
                               binmode: true)

      assert_equal File.binread(expected), output
    end
  end
end
