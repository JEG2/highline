# coding: utf-8

# Builds mruby with HighLine and its tests. "rake mruby:test" uses it.
MRuby::Build.new do |conf|
  conf.toolchain
  conf.gembox "default"
  conf.gem File.expand_path("..", __dir__)
  conf.gem File.expand_path("import", __dir__)
  conf.cc.defines << "MRB_UTF8_STRING"
  conf.enable_test
end
