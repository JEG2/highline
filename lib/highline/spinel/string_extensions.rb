# coding: utf-8

require_relative "string_styles"

class HighLine
  # (see lib/highline/string_extensions.rb)
  def self.String(s) # rubocop:disable Naming/MethodName
    HighLine::String.new(s)
  end

  # The methods that the regular StringExtensions defines dynamically.
  # Styles like #rgb_ff0000 depend on method_missing, so they are only
  # available as rgb("ff0000").
  module StringExtensions
    def color(*args)
      HighLine::String.new(HighLine.color(self, *args))
    end

    def foreground(*args)
      color(*args)
    end

    def on(arg)
      color("on_#{arg}".to_sym)
    end

    def uncolor
      HighLine::String.new(HighLine.uncolor(self))
    end

    def rgb(*colors)
      color("rgb_#{setup_color_code(*colors)}".to_sym)
    end

    def on_rgb(*colors)
      color("on_rgb_#{setup_color_code(*colors)}".to_sym)
    end

    private

    def setup_color_code(*colors)
      color_code = Style.rgb_hex(*colors)
      raise "Bad RGB color #{colors.inspect}" unless
        color_code.match?(/\A[a-fA-F0-9]{6}/)

      color_code
    end
  end
end
