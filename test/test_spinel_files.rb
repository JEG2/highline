#!/usr/bin/env ruby
# coding: utf-8

require "test_helper"
require_relative "../spinel/generate"

class TestSpinelFiles < Minitest::Test
  def test_generated_files_are_up_to_date
    SpinelGenerator.files.each do |name, source|
      path = File.join(SpinelGenerator::DIR, name)
      message = 'Run "rake spinel:generate"'

      assert_equal source, File.read(path), message
    end
  end

  def test_package_has_the_version_of_the_gem
    manifest = File.read(File.expand_path("../spin.toml", __dir__))

    assert_includes manifest, %(version = "#{HighLine::VERSION}"\n)
  end
end
