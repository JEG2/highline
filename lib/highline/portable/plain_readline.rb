# coding: utf-8

class HighLine
  # Replaces Reline where it is not available: shows the prompt and reads
  # the line without line edition and without auto-completion.
  class Terminal
    # @param (see #get_line)
    def get_line_with_readline(question, highline)
      highline.say(question)
      get_line_default(highline) || ""
    end
  end
end
