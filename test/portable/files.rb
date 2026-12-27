# coding: utf-8

require "highline"
require "highline/simulate"
require_relative "support"

here = File.dirname(__FILE__)

scenario("file", "men\n") do |c|
  file = c.ask("File?  ", File) { |q| q.directory = here; q.glob = "*.rb" }
  line = file.gets
  file.close
  line
end
scenario("retry", "nothing\nsay\n") do |c|
  file = c.ask("File?  ", File) do |q|
    q.directory = here
    q.glob = "s*.rb"
    q.responses[:no_completion] = "No such file."
  end
  file.close
  File.basename(file.path)
end

output = FakeOutput.new
HighLine.default_instance = HighLine.new(FakeInput.new(""), output)
HighLine::Simulate.with("Ann", "18") do
  puts HighLine.ask("Name?  ")
  puts HighLine.ask("Age?  ", Integer)
end
puts output.string
