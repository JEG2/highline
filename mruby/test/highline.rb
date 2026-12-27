# Tests of what is specific to the mrbgem. The behavior shared with the
# RubyGem is tested by the scenarios of test/portable.

class FakeTTY
  attr_reader :string

  def initialize(input = "")
    @chars = input.chars
    @string = ""
  end

  def getc
    @chars.shift
  end

  def print(text)
    @string << text.to_s
    nil
  end

  def puts(text = "")
    @string << text.to_s
    @string << "\n" unless @string.end_with?("\n")
    nil
  end

  def flush; end

  def tty?
    false
  end
end

def highline_render(template)
  output = FakeTTY.new
  HighLine.new(FakeTTY.new, output).say(template)
  output.string
end

assert("HighLine::VERSION") do
  assert_kind_of String, HighLine::VERSION
end

assert("HighLine::MRuby::ERB with code") do
  assert_equal "012\n", highline_render("<% 3.times do |i| %><%= i %><% end %>")
  assert_equal "HI\n", highline_render("<%= 'hi'.upcase %>")
  assert_equal "a\nb\n", highline_render("% %w[a b].each do |x|\n<%= x %>\n% end\n")
  assert_equal "% a\n", highline_render("%% a\n")
  assert_equal "<% a %>\n", highline_render("<%% a %>")
  assert_equal "a <% b\nx\n", highline_render("a <%% b\n% if true\nx\n% end\n")
  assert_equal "%>\n", highline_render("<%= '%%>' %>")
  assert_equal "ab\n", highline_render("a<%# comment %>b")
  assert_equal "\#{x} \"\\\n", highline_render("\#{x} \"\\")
  assert_raise(ArgumentError) { highline_render("<%= 1") }
end

assert("HighLine::MRuby::ERB with style constants") do
  assert_equal "\e[1mx\e[0m\n", highline_render("<%= BOLD %>x<%= CLEAR %>")
  assert_equal "\e[38;5;196mx\n", highline_render("<%= RGB_FF0000 %>x")
end

assert("HighLine::Question#selection filters the files") do
  names = lambda do |glob|
    question = HighLine::Question.new("", File) { |q| q.glob = glob }
    regexp = question.send(:glob_to_regexp, glob)
    %w[a.rb b.rb c.txt a+rb a-b].select { |name| name =~ regexp }
  end

  assert_equal %w[a.rb b.rb], names.call("*.rb")
  assert_equal %w[a.rb], names.call("a.rb")
  assert_equal %w[a.rb b.rb c.txt], names.call("*.{rb,txt}")
  assert_equal %w[b.rb], names.call("[!ac]*")
  assert_equal %w[a.rb a+rb], names.call("a?rb")
end

assert("HighLine::MRuby::Terminal without a terminal") do
  termios = HighLine::MRuby::Terminal

  assert_nil termios.size(-1)
  assert_nil termios.disable_echo(-1)
  assert_raise(ArgumentError) { termios.restore(-1, "x") }
end

assert("HighLine#ask interrupted by Ctrl-C") do
  cli = HighLine.new(FakeTTY.new("ab\x03"), FakeTTY.new)

  assert_raise(HighLine::Interrupt) { cli.ask("? ") { |q| q.echo = false } }
end
