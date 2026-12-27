# coding: utf-8

require "highline"
require_relative "support"

scenario("plain") { |c| c.say("Hello") }
scenario("same line") { |c| c.say("Hello ") }
scenario("empty") { |c| c.say("") }
scenario("colored space") { |c| c.say("<%= color('Hi ', :red) %>") }
scenario("color") { |c| c.say("This is <%= color('bold', BOLD) %>!") }
scenario("many") { |c| c.say(%q(<%= color("a b", :red, :on_white) %>.)) }
scenario("constants") { |c| c.say("<%= BLINK %>blink<%= CLEAR %>") }
scenario("rgb") { |c| c.say("<%= RGB_FF0000 %>red<%= CLEAR %>") }
scenario("nested") { |c| c.say(%q(<%= color("in #{color('x', :red)}", :bold) %>)) }
scenario("plus") { |c| c.say("<%= 'a' + color('b', :red) + \"\\tc\" %>") }
scenario("escapes") { |c| c.say("<%% literal %> <%# comment %>|") }
scenario("percent") { |c| c.say("%% literal\n100% sure") }
scenario("unicode") { |c| c.say("ação <%= color('é', :red) %>") }

letters = %w[one two three four five six seven]
scenario("rows") { |c| c.say("<%= list(['a', 'b']) %>") }
scenario("inline") { |c| c.say("<%= list(['a', 'b', 'c'], :inline, ' and ') %>") }
scenario("across") { |c| c.list(letters, :columns_across, 3) }
scenario("down") { |c| c.list(letters, :columns_down, 3) }
scenario("uneven across") { |c| c.list(letters, :uneven_columns_across) }
scenario("uneven down") { |c| c.list(letters, :uneven_columns_down, 2) }
scenario("list template") { |c| c.list(["<%= color('a', :red) %>", "b"], :inline) }
scenario("list say") { |c| c.say("<%= list(#{letters.inspect}, :columns_across, 2) %>") }
scenario("list empty") { |c| c.list([]) }

scenario("wrap") { |c| c.wrap_at = 20; c.say("A long line that needs to be wrapped <%= color('here', :red) %>.") }
scenario("wrap word") { |c| c.wrap_at = 5; c.say("abcdefghijkl") }
scenario("indent") { |c| c.indent { |i| i.say("one\ntwo") } }
scenario("indent levels") { |c| c.indent(2, "text") }
scenario("page", "\nq\n") { |c| c.page_at = 2; c.say("1\n2\n3\n4\n5\n6\n") }
scenario("newline") { |c| c.newline }
