# coding: utf-8

require "highline"
require_relative "support"

scenario("simple", "2\n") { |c| c.choose("ruby", "crystal") }
scenario("by name", "cry\n") { |c| c.choose("ruby", "crystal") }
scenario("retry", "x\n1\n") { |c| c.choose("ruby", "crystal") }
scenario("symbols", "1\n") { |c| c.choose(:ruby, :crystal) }

def languages(menu)
  menu.choice(:ruby) { "chose ruby" }
  menu.choices(:crystal, :elixir) { |name| "other: #{name}" }
end

scenario("actions", "ruby\n") { |c| c.choose { |m| languages(m) } }
scenario("shared action", "3\n") { |c| c.choose { |m| languages(m) } }
scenario("header", "1\n") do |c|
  c.choose do |m|
    m.header = "Languages"
    m.prompt = "Which one?  "
    languages(m)
  end
end
scenario("letters", "b\n") { |c| c.choose { |m| m.index = :letter; m.index_suffix = ") "; languages(m) } }
scenario("capital letters", "B\n") { |c| c.choose { |m| m.index = :capital_letter; languages(m) } }
scenario("bullets", "elixir\n") { |c| c.choose { |m| m.index = "*"; languages(m) } }
scenario("one line", "ruby\n") { |c| c.choose { |m| m.layout = :one_line; m.header = "Lang"; m.prompt = "?  "; languages(m) } }
scenario("menu only", "ruby\n") { |c| c.choose { |m| m.layout = :menu_only; languages(m) } }
scenario("custom layout", "1\n") do |c|
  c.choose do |m|
    m.layout = "<%= list(menu, :inline) %>\n<%= prompt %>"
    languages(m)
  end
end
scenario("columns", "1\n") { |c| c.choose { |m| m.flow = :columns_across; m.list_option = 2; languages(m) } }
scenario("default", "\n") { |c| c.choose { |m| m.default = "ruby"; languages(m) } }
scenario("hidden", "secret\n") { |c| c.choose { |m| languages(m); m.hidden(:secret) { "found" } } }
scenario("index color", "1\n") { |c| c.choose { |m| m.index_color = :rgb_77bbff; languages(m) } }
scenario("text", "1\n") { |c| c.choose { |m| m.choice("a", nil, "Option <%= color('A', :red) %>") } }
scenario("nil on handled", "1\n") { |c| c.choose { |m| m.nil_on_handled = true; languages(m) } }
scenario("select by index", "ruby\n1\n") { |c| c.choose { |m| m.select_by = :index; languages(m) } }

scenario("shell", "load a file\n") do |c|
  c.choose do |m|
    m.shell = true
    m.choice(:load, "Load a file.") { |command, details| "#{command}: #{details}" }
    m.choice(:quit, "Exit.") { "bye" }
  end
end
scenario("help", "help load\n") do |c|
  c.choose do |m|
    m.shell = true
    m.choice(:load, "Load a file.") { "loaded" }
    m.choice(:quit, "Exit.") { "bye" }
  end
end
scenario("help index", "help\n") do |c|
  c.choose do |m|
    m.shell = true
    m.choice(:load, "Load a file.") { "loaded" }
    m.choice(:quit, "Exit.") { "bye" }
  end
end

scenario("gather", "1\n2\n") { |c| c.choose { |m| m.gather = 2; languages(m) } }
scenario("gather hash", "1\n2\n") do |c|
  answers = c.choose do |m|
    m.gather = { "first" => nil, "second" => nil }
    m.header = "Pick"
    m.choice(:a) { "A" }
    m.choice(:b) { "B" }
  end
  answers.to_a # Hash#inspect changed on Ruby 3.4
end
scenario("confirm", "1\ny\n") { |c| c.choose { |m| m.confirm = "Really?  "; languages(m) } }
scenario("echo", "2\n") { |c| c.choose { |m| m.echo = "*"; languages(m) } }
