# coding: utf-8

class HighLine
  module MRuby
    # Terminal based on the functions of mruby/src/terminal.c. They return
    # nil when the file is not a terminal.
    class Terminal < HighLine::Terminal
      # (see Terminal#terminal_size)
      def terminal_size
        Terminal.size(output.fileno) || super
      end

      # Characters are available without waiting for the end of the line.
      def raw_no_echo_mode
        @saved_mode = Terminal.disable_echo(input.fileno) if input.tty?
      end

      # (see Terminal#restore_mode)
      def restore_mode
        Terminal.restore(input.fileno, @saved_mode) if @saved_mode
        @saved_mode = nil
      end

      # @return [String] one character
      # @raise [Interrupt] if it is Ctrl-C
      def get_character
        character = input.getc
        raise Interrupt if character == "\x03" && @saved_mode

        character
      end
    end
  end

  class Terminal
    # mruby has no io/console and Kernel#system.
    def self.probe_terminal(input, output)
      MRuby::Terminal.new(input, output)
    end
  end
end
