# coding: utf-8

require "highline/import"
require_relative "support"

# Uses the shortcuts of highline/import on in-memory streams.
def import_scenario(name, input = "")
  output = FakeOutput.new
  HighLine.default_instance = HighLine.new(FakeInput.new(input), output)
  answer = yield
  puts "#{name}: #{answer.inspect}"
  puts "  #{output.string.inspect}"
end

import_scenario("say") { say("Hello, <%= color('world', :red) %>!") }
import_scenario("ask", "42\n") { ask("Number?  ", Integer) }
import_scenario("ask block", "\n") { ask("Name?  ") { |q| q.default = "Ann" } }
import_scenario("agree", "y\n") { agree("Ok?  ") }
import_scenario("choose", "2\n") { choose("a", "b") }
import_scenario("choose block", "1\n") { choose { |m| m.choice(:a) { "A" } } }
import_scenario("or_ask") { "20".or_ask("Number?  ", Integer) }
import_scenario("or_ask integer") { 20.or_ask("Number?  ", Integer) }
import_scenario("class methods") { HighLine.color("x", :red) }
import_scenario("no color") do
  HighLine.use_color = false
  HighLine.color("x", :red)
end
