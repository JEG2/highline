# coding: utf-8

require_relative "../../lib/highline/version"
require_relative "../strip_requires"

# The equivalent of require "highline/import": defines agree, ask, choose
# and say as global methods.
MRuby::Gem::Specification.new("mruby-highline-import") do |spec|
  spec.license = "Ruby"
  spec.authors = ["James Edward Gray II", "HighLine contributors"]
  spec.summary = "Global methods for HighLine"
  spec.version = HighLine::VERSION

  spec.add_dependency "mruby-highline"
  spec.rbfiles = HighLineMrbgem.strip_requires(
    spec, %w[lib/highline/import.rb], File.expand_path("../..", dir)
  )
end
