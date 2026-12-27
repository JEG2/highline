#!/usr/bin/env ruby
# coding: utf-8

require "test_helper"
require "highline/portable/erb_parser"

class TestERBParser < Minitest::Test
  TEMPLATES = [
    "",
    "plain\ntext",
    "a <%= 1 %> b <%= 2 %>\n<%= 3 %>",
    "<% 2.times do |i| %>x<%= i %><% end %>",
    "% 2.times do\nhi\n% end\nbye",
    "a <%# comment %> b <% %> c",
    "<%# a comment\n% in two lines %>x",
    "<%= [1,\n2].size %>",
    "%% line\n%% <%= 1 %>\n 10%\n100% sure\n",
    "<%% literal %> <%= '%%>' %> %%>",
    "a <%% b\n% 2.times do\nhi\n% end\n",
    "ação <%= 'ü' %>\n"
  ].freeze

  def parse(source)
    HighLine::Portable::ERBParser.new(source).parse
  end

  def render(source)
    code = parse(source).map do |part|
      case part.kind
      when :text then "out << #{part.content.dump}\n"
      when :expression then "out << (#{part.content}).to_s\n"
      else "#{part.content}\n"
      end
    end
    eval("out = +''\n#{code.join}out")
  end

  def test_same_results_as_erb
    TEMPLATES.each do |source|
      assert_equal ERB.new(source, trim_mode: "%").result, render(source), source
    end
  end

  def test_kinds_of_the_parts
    parts = parse("a<%= b %>\n% c\n<% d %><%# e %>")

    assert_equal [[:text, "a"], [:expression, " b "], [:text, "\n"],
                  [:code, " c"], [:code, " d "]],
                 parts.map { |part| [part.kind, part.content] }
  end

  def test_unterminated_tag
    assert_raises(ArgumentError) { parse("a <%= b") }
  end
end
