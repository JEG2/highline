# coding: utf-8

class HighLine
  # Code for the Ruby implementations that lack a library of CRuby.
  # @api private
  module Portable
    # Splits a template in the same way that ERB does with trim_mode: "%".
    class ERBParser
      # A piece of the template.
      class Part
        # @return [Symbol] :text, :expression (<%= %>) or :code (<% %> and
        #   the lines that start with "%")
        attr_reader :kind

        # @return [String] the text or the Ruby code
        attr_reader :content

        def initialize(kind, content)
          @kind = kind
          @content = content
        end
      end

      # @param source [String] a template with ERB tags
      def initialize(source)
        @source = source
        @parts = []
        @text = +""
        @tag = +""
        @inside_tag = false
      end

      # @return [Array<Part>] without the comments (<%# %>)
      # @raise [ArgumentError] if the last tag is not closed
      def parse
        @source.each_line { |line| parse_line(line) }
        raise ArgumentError, "unterminated template tag: <%#{@tag}" if @inside_tag

        finish_text
        @parts
      end

      private

      def parse_line(line)
        rest = line
        if !@inside_tag && line.start_with?("%")
          rest = line[1..-1].to_s
          unless rest.start_with?("%") # "%%" is an escaped "%"
            finish_text
            @parts << Part.new(:code, rest.chomp)
            return
          end
        end

        rest = @inside_tag ? parse_tag(rest) : parse_text(rest) until rest.empty?
      end

      # @return [String] what comes after the text
      def parse_text(line)
        size = line.index("<%")
        @text << (size ? line[0, size].to_s : line)
        return "" unless size

        rest = line[(size + 2)..-1].to_s
        if rest.start_with?("%") # "<%%" is an escaped "<%"
          @text << "<%"
          return rest[1..-1].to_s
        end

        finish_text
        @inside_tag = true
        rest
      end

      # @return [String] what comes after the tag
      def parse_tag(line)
        size = line.index("%>")
        content = size ? line[0, size].to_s : line

        if size && content.end_with?("%") # "%%>" is an escaped "%>"
          @tag << content << ">"
        else
          @tag << content
          finish_tag if size
        end
        size ? line[(size + 2)..-1].to_s : ""
      end

      def finish_text
        @parts << Part.new(:text, @text) unless @text.empty?
        @text = +""
      end

      def finish_tag
        if @tag.start_with?("=")
          @parts << Part.new(:expression, @tag[1..-1].to_s)
        elsif !@tag.start_with?("#")
          @parts << Part.new(:code, @tag)
        end
        @tag = +""
        @inside_tag = false
      end
    end
  end
end
