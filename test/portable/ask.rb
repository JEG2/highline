# coding: utf-8

require "highline"
require_relative "support"

class FullName
  attr_reader :first, :last

  def self.parse(text)
    raise ArgumentError, "invalid value for FullName" unless text.include?(",")
    parts = text.split(",")
    new(parts[1].to_s.strip, parts[0].to_s.strip)
  end

  def initialize(first, last)
    @first = first
    @last = last
  end
end

scenario("string", "Ann\n") { |c| c.ask("Name?  ") }
scenario("newline", "Ann\n") { |c| c.ask("Name?") }
scenario("integer", "42\n") { |c| c.ask("Age?  ", Integer) }
scenario("integer retry", "x\n42\n") { |c| c.ask("Age?  ", Integer) }
scenario("integer sum", "42\n") { |c| c.ask("Age?  ", Integer) + 1 }
scenario("float", "x\n4.5\n") { |c| c.ask("Price?  ", Float) }
scenario("symbol", "abc\n") { |c| c.ask("Sym?  ", Symbol) }
scenario("regexp", "a+\n") { |c| c.ask("Pattern?  ", Regexp) }
scenario("highline string", "abc\n") { |c| c.ask("S?  ", HighLine::String).red.to_s }
scenario("lambda", "a,b\n") { |c| c.ask("List?  ", ->(s) { s.split(",") }) }
scenario("choices", "b\nba\n") { |c| c.ask("Fruit?  ", %w[apple banana blueberry]) }
scenario("choices none", "x\napple\n") { |c| c.ask("Fruit?  ", %w[apple banana]) }
scenario("parse", "Doe\nDoe, Ann\n") { |c| c.ask("Who?  ", FullName).first }

scenario("default", "\n") { |c| c.ask("Name?  ") { |q| q.default = "Bob" } }
scenario("no hint", "\n") { |c| c.ask("Name?  ") { |q| q.default = "Bob"; q.default_hint_show = false } }
scenario("validate", "abc\n123\n") { |c| c.ask("Zip?  ") { |q| q.validate = /\A\d+\Z/ } }
scenario("validate proc", "a\nabc\n") { |c| c.ask("Long?  ") { |q| q.validate = ->(s) { s.size > 2 } } }
scenario("in", "5\n1\n") { |c| c.ask("Number?  ", Integer) { |q| q.in = 1..3 } }
scenario("above below", "0\n11\n5\n") do |c|
  c.ask("Number?  ", Integer) { |q| q.above = 0; q.below = 10 }
end
scenario("responses", "x\n1\n") do |c|
  c.ask("Number?  ", Integer) do |q|
    q.responses[:invalid_type] = "Not a number!"
    q.responses[:ask_on_error] = :question
  end
end
scenario("case", "ab\n") { |c| c.ask("State?  ") { |q| q.case = :up } }
scenario("capitalize", "ann\n") { |c| c.ask("Name?  ") { |q| q.case = :capitalize } }
scenario("collapse", " a   b \n") { |c| c.ask("Text?  ") { |q| q.whitespace = :strip_and_collapse } }
scenario("remove", " a   b \n") { |c| c.ask("Text?  ") { |q| q.whitespace = :remove } }
scenario("keep", " a \n") { |c| c.ask("Text?  ") { |q| q.whitespace = nil } }
scenario("confirm", "a\nno\nb\nyes\n") { |c| c.ask("File?  ") { |q| q.confirm = "Overwrite <%= answer %>?  " } }
scenario("confirm true", "a\ny\n") { |c| c.ask("File?  ") { |q| q.confirm = true } }
scenario("confirm proc", "a\ny\n") { |c| c.ask("File?  ") { |q| q.confirm = ->(a) { "Sure about #{a}?  " } } }
scenario("first answer") { |c| c.ask("Name?  ") { |q| q.first_answer = "Ann" } }

scenario("agree", "yes\n") { |c| c.agree("Ok?  ") }
scenario("agree retry", "maybe\nn\n") { |c| c.agree("Ok?  ") }
scenario("agree character", "y") { |c| c.agree("Ok?  ", true) }

scenario("gather", "a\nb\n") { |c| c.ask("Names?  ") { |q| q.gather = 2 } }
scenario("gather until", "1\n2\n\n") { |c| c.ask("Numbers?  ") { |q| q.gather = "" } }
scenario("gather regexp", "a\nb\nend\n") { |c| c.ask("Lines?  ") { |q| q.gather = /end/ } }
scenario("gather hash", "18\n21\n") do |c|
  answers = c.ask("<%= key %>?  ", Integer) do |q|
    q.gather = { "Age" => nil, "Size" => nil }
  end
  answers.to_a # Hash#inspect changed on Ruby 3.4
end
scenario("verify", "a\nb\nc\nc\n") do |c|
  c.ask("Password?  ") { |q| q.gather = 2; q.verify_match = true }
end

scenario("character", "abc") { |c| c.ask("Key?  ") { |q| q.character = true } }
scenario("getc", "abc") { |c| c.ask("Key?  ") { |q| q.character = :getc } }
scenario("character echo", "abc") { |c| c.ask("Key?  ") { |q| q.character = true; q.echo = "*" } }
scenario("password", "secret\n") { |c| c.ask("Password?  ") { |q| q.echo = "*" } }
scenario("no echo", "secret\n") { |c| c.ask("Password?  ") { |q| q.echo = false } }
scenario("backspace", "abx\bc\n") { |c| c.ask("Password?  ") { |q| q.echo = "*" } }
scenario("clear line", "ab\u0015c\n") { |c| c.ask("Password?  ") { |q| q.echo = "*" } }
scenario("arrows", "a\e[Ab\n") { |c| c.ask("Password?  ") { |q| q.echo = false } }
scenario("limit", "abcdef") { |c| c.ask("Code?  ") { |q| q.limit = 3 } }
scenario("overwrite", "abc\n") { |c| c.ask("Password?  ") { |q| q.echo = "*"; q.overwrite = true } }

scenario("eof") { |c| c.ask("Name?  ") }
scenario("no eof") { |c| c.track_eof = false; c.ask("Name?  ") }
scenario("date", "x\n2026-12-27\n") do |c|
  c.ask("Date?  ", ->(s) { s =~ /\d/ ? s : raise(ArgumentError, "invalid value for Date") })
end
