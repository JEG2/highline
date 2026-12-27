# coding: utf-8

require "highline"
require_relative "support"

scenario("color") { |c| c.color("text", :red) }
scenario("many styles") { |c| c.color("text", :bold, :on_blue) }
scenario("constant") { |c| c.color("text", HighLine::BRIGHT_RED) }
scenario("style object") { |c| c.color("text", HighLine::GREEN_STYLE) }
scenario("rgb") { |c| c.color("text", :rgb_ff8000) }
scenario("on rgb") { |c| c.color("text", :on_rgb_ff8000) }
scenario("color code") { |c| c.color_code(:underline, :light_cyan) }
scenario("uncolor") { |c| c.uncolor(c.color("text", :red, :bold)) }
scenario("unknown") { |c| c.color("text", :no_such_color) }
scenario("no color") { |c| c.use_color = false; c.color("text", :red) }
scenario("on") { HighLine::Style(:red).on.code }
scenario("bright") { HighLine::Style(:red).bright.name }
scenario("rgb value") { HighLine::Style(:yellow).rgb }
scenario("style list") { HighLine::Style(:bold, :red).code }
scenario("ansi to hex") { HighLine::Style.ansi_rgb_to_hex(208) }

scenario("string style") { HighLine::String("text").red.to_s }
scenario("string chain") { HighLine::String("text").bold.on_blue.to_s }
scenario("string color") { HighLine::String("text").color(:green, :bold).to_s }
scenario("string rgb") { HighLine::String("text").rgb("ff0000").to_s }
scenario("string rgb numbers") { HighLine::String("text").rgb(1, 2, 255).to_s }
scenario("string on rgb") { HighLine::String("text").on_rgb("00ff00").to_s }
scenario("string uncolor") { HighLine::String("text").red.uncolor.to_s }

scheme = HighLine::ColorScheme.new do |s|
  s[:headline] = [:bold, :yellow, :on_black]
  s[:horizontal_line] = [:bold, :white]
end
HighLine.color_scheme = scheme
scenario("scheme") { |c| c.color("text", :headline) }
scenario("scheme template") { |c| c.say("<%= color('text', :headline) %>") }
scenario("scheme keys") { scheme.keys }
scenario("scheme include") { [scheme.include?(:headline), scheme.include?(:x)] }
HighLine.add_to_color_scheme(extra: [:red])
scenario("scheme extended") { |c| c.color("text", :extra) }
HighLine.reset_color_scheme
scenario("scheme off") { HighLine.using_color_scheme? }
HighLine.color_scheme = HighLine::SampleColorScheme.new
scenario("sample scheme") { |c| c.color("text", :critical) }
