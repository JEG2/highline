# coding: utf-8

# In-memory streams for the portable scenarios. They only need what every
# supported Ruby implementation has.
class FakeInput
  def initialize(text)
    @text = text
    @position = 0
  end

  def gets
    return nil if eof?
    rest = @text[@position..-1].to_s
    size = rest.index("\n")
    line = size ? rest[0, size + 1].to_s : rest
    @position += line.size
    line
  end

  def getc
    return nil if eof?
    char = @text[@position].to_s
    @position += 1
    char
  end

  def eof?
    @position >= @text.size
  end

  def tty?
    false
  end

  # Used by the io/console terminal on CRuby.
  def getch(**_options)
    getc
  end

  attr_accessor :echo
end

class FakeOutput
  attr_reader :string

  def initialize
    @string = +""
  end

  def print(*args)
    args.each { |arg| @string << arg.to_s }
    nil
  end

  def puts(*args)
    @string << "\n" if args.empty?
    args.each do |arg|
      text = arg.to_s
      @string << text
      @string << "\n" unless text.end_with?("\n")
    end
    nil
  end

  def flush
    nil
  end

  def tty?
    false
  end
end

# Runs a block with a HighLine that reads the given text and shows its
# answer and its output.
def scenario(name, input = "")
  output = FakeOutput.new
  cli = HighLine.new(FakeInput.new(input), output)
  begin
    answer = yield(cli)
    puts "#{name}: #{answer.inspect}"
  rescue StandardError => e
    puts "#{name}: raised #{e.class}"
    warn "#{name}: #{e.message}" if ENV["DEBUG"]
  end
  # The address and the path of a Proc change in every run.
  puts "  #{output.string.gsub(/#<Proc:[^>]*>/, '#<Proc>').inspect}"
end
