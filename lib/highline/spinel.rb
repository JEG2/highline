# coding: utf-8

# Replaces what Spinel can not compile. Only lib/highline.rb loads it.
require "io/console"
require_relative "portable/plain_readline"
require_relative "spinel/terminal"
require_relative "spinel/erb"
require_relative "spinel/builtin_styles"
require_relative "spinel/string_extensions"

class HighLine
  ERB = Spinel::ERB

  class Terminal
    def self.probe_terminal(input, output)
      Spinel::Terminal.new(input, output)
    end
  end

  class TemplateRenderer
    def template_context
      self
    end

    # Spinel::ERB never calls it, and the original does not compile.
    def method_missing(name, *_args)
      raise NoMethodError, "undefined method #{name}"
    end
  end
end
