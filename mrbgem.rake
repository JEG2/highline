# coding: utf-8

require_relative "lib/highline/version"
require_relative "mruby/strip_requires"

MRuby::Gem::Specification.new("mruby-highline") do |spec|
  spec.license = "Ruby"
  spec.authors = ["James Edward Gray II", "HighLine contributors"]
  spec.summary = "HighLine is a high-level command-line IO library."
  spec.version = HighLine::VERSION
  spec.homepage = "https://github.com/JEG2/highline"

  %w[array-ext class-ext dir enum-ext enumerator error eval hash-ext io
     kernel-ext metaprog numeric-ext object-ext proc-ext range-ext regexp
     sprintf string-ext symbol-ext].each do |name|
    spec.add_dependency "mruby-#{name}", core: "mruby-#{name}"
  end

  # The files are in the order in which they must run.
  # The ones of lib/highline/mruby replace what depends on CRuby libraries.
  files = %w[
    lib/highline/mruby/interrupt.rb
    lib/highline/portable/erb_parser.rb
    lib/highline/mruby/erb.rb
    lib/highline/version.rb
    lib/highline/custom_errors.rb
    lib/highline/completion.rb
    lib/highline/terminal.rb
    lib/highline/portable/plain_readline.rb
    lib/highline/mruby/terminal.rb
    lib/highline/question.rb
    lib/highline/question/answer_converter.rb
    lib/highline/mruby/question.rb
    lib/highline/question_asker.rb
    lib/highline/menu.rb
    lib/highline/menu/item.rb
    lib/highline/color_scheme.rb
    lib/highline/style.rb
    lib/highline/wrapper.rb
    lib/highline/paginator.rb
    lib/highline/template_renderer.rb
    lib/highline/statement.rb
    lib/highline/list.rb
    lib/highline/list_renderer.rb
    lib/highline/builtin_styles.rb
    lib/highline.rb
    lib/highline/string_extensions.rb
    lib/highline/string.rb
    lib/highline/simulate.rb
  ]
  spec.rbfiles = HighLineMrbgem.strip_requires(spec, files, dir)

  spec.objs = %w[mruby/src/terminal].map { |name| objfile("#{build_dir}/#{name}") }
  spec.test_rbfiles = Dir["#{dir}/mruby/test/*.rb"].sort
end
