# coding: utf-8

class HighLine
  module MRuby
    # Replaces ERB, that does not exist on mruby.
    # @api private
    class ERB
      # @param source [String] a template with ERB tags
      # @param trim_mode [String] ignored: it always works like "%"
      def initialize(source, trim_mode: "%")
        @source = source
      end

      # @param context [Binding] where the code of the template runs
      # @return [String] the rendered template
      def result(context)
        # Unlike Binding#eval, it looks for the missing constants (like BOLD)
        # in the class of the receiver.
        context.receiver.instance_eval(code)
      end

      private

      # Ruby code that renders the template.
      def code
        code = "_erbout = ''\n"
        Portable::ERBParser.new(@source).parse.each do |part|
          code += case part.kind
                  when :text then "_erbout << #{part.content.inspect}\n"
                  when :expression then "_erbout << ((#{part.content}).to_s)\n"
                  else "#{part.content}\n"
                  end
        end
        code + "_erbout\n"
      end
    end
  end

  ERB = MRuby::ERB
end
