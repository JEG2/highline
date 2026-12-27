# coding: utf-8

class HighLine
  module Spinel
    # Terminal for programs compiled by Spinel, where IO#echo= is missing.
    # The modes are changed by the stty command.
    class Terminal < HighLine::Terminal
      # (see Terminal#terminal_size)
      def terminal_size
        output.winsize.reverse
      rescue StandardError
        [80, 24]
      end

      # Characters are available without waiting for the end of the line.
      # Ctrl-C keeps on interrupting the program.
      def raw_no_echo_mode
        save_stty
        system("stty", "-echo", "-icanon", "min", "1") if @stty_save
      end

      # (see Terminal#restore_mode)
      def restore_mode
        restore_stty
      end

      # (see Terminal#get_character)
      def get_character
        input.getc
      end
    end
  end
end
