#!/usr/bin/env ruby
# coding: utf-8

require "test_helper"
require "highline/spinel/erb"

# Spinel::ERB must render like ERB everything that it supports.
class TestSpinelERB < Minitest::Test
  TEMPLATES = [
    "",
    "plain",
    "<%= color('a', :red) %>",
    "<%= color 'a', :red %>",
    '<%= color("a\\tb\\u00e9\\e[0m", :red, BOLD) %>!',
    "<%=color('it\\'s', ON_RED)%>",
    "<%= 'a' + \"b\" + ('c' + 'd') %>",
    %q(<%= "x#{color('y', :red)}z #{1}" %>),
    '<%= "\#{no}" %>',
    "<%= BOLD %>x<%= CLEAR %>",
    "<%= RGB_FF0000 %>x",
    "<%= header %>|<%= prompt %>|<%= answer %>|<%= key %>",
    "<%= list(['a', \"b\"], :inline, ' and ') %>",
    "<%= list([:a, 'b', 3], :columns_across, 2) %>",
    "<%= list(menu) %>",
    "<%= nil %><%= true %><%= -12 %><%= [] %>",
    "a <%# comment %> b",
    "a <% %> b",
    "<%% literal %> <%= 'x %%> y' %>",
    "%% line\nother\n%% line",
    "%% <%= key %> <%% b\n%% c",
    "100% sure\n 10%\n",
    "<%= list( menu, :rows,\nnil ) %>",
    "ação <%= color('ü', :red) %>"
  ].freeze

  UNSUPPORTED = [
    "<% 3.times do %>x<% end %>",
    "<%= 1 * 2 %>",
    "<%= system('true') %>",
    "<%= 'a'.upcase %>",
    "<%= header ? 'a' : 'b' %>",
    "<%= 'open %>",
    "<%= color('a', :red %>",
    "<%= \"\\x41\" %>",
    "% puts 1\n"
  ].freeze

  def setup
    @highline = HighLine.new(StringIO.new, StringIO.new)
    @highline.key = "the key"
    @menu = HighLine::Menu.new do |menu|
      menu.header = "Header"
      menu.prompt = "Prompt"
      menu.choices("one", "two")
    end
    @menu.answer = "one"
  end

  def render(template)
    HighLine::TemplateRenderer.new(template, @menu, @highline)
  end

  def test_same_results_as_erb
    TEMPLATES.each do |source|
      expected = render(ERB.new(source, trim_mode: "%")).render
      actual = HighLine::Spinel::ERB.new(source).result(render(nil))

      assert_equal expected, actual, source
    end
  end

  def test_refuses_unsupported_code
    UNSUPPORTED.each do |source|
      assert_raises(NotImplementedError, source) do
        HighLine::Spinel::ERB.new(source).result(render(nil))
      end
    end
  end

  def test_unterminated_tag
    assert_raises(ArgumentError) do
      HighLine::Spinel::ERB.new("<%= color").result(render(nil))
    end
  end
end
