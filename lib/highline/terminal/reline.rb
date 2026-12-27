# coding: utf-8

class HighLine
  # Line edition and auto-completion based on Reline.
  class Terminal
    # Get one line using #readline_read
    # @param (see #get_line)
    def get_line_with_readline(question, highline)
      require "reline" # load only if needed

      raw_answer = readline_read(question, highline)

      if !raw_answer && highline.track_eof?
        raise EOFError, "The input stream is exhausted."
      end

      raw_answer || ""
    end

    # Use readline to read one line
    # @param question [HighLine::Question] question from where to get
    #   autocomplete candidate strings
    def readline_read(question, highline)
      # prep auto-completion
      unless question.selection.empty?
        Reline.completion_proc = lambda do |str|
          question.selection.grep(/\A#{Regexp.escape(str)}/)
        end
      end

      # TODO: Check if this is still needed after Reline
      # work-around ugly readline() warnings
      old_verbose = $VERBOSE
      $VERBOSE    = nil

      raw_answer  = run_preserving_stty do
        prompt = highline.render_and_ident_statement(question)
        Reline.readline(prompt, true)
      end

      $VERBOSE = old_verbose

      raw_answer
    end
  end
end
