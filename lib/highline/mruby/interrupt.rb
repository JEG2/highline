# coding: utf-8

class HighLine
  # HighLine raises Interrupt when Ctrl-C is typed while the echo is off.
  # mruby has no such exception.
  class Interrupt < Exception
    def initialize(message = "Interrupt")
      super
    end
  end
end
