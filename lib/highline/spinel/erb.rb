# coding: utf-8

require_relative "../portable/erb_parser"

class HighLine
  module Spinel
    # Renders the most common ERB templates without evaluating Ruby code.
    # It is used where +eval+ is not available, like in programs compiled by
    # Spinel.
    #
    # The code inside of <%= %> may have:
    #
    # * calls to color, list, key, menu, header, prompt, answer and
    #   answer_type
    # * strings (with interpolation), symbols, integers, arrays, true, false
    #   and nil
    # * style constants like BOLD, ON_RED or RGB_FF0000
    # * the + operator
    #
    # Anything else raises NotImplementedError.
    class ERB
      # @return [String] the template
      attr_reader :source

      # @param source [String] a template with ERB tags
      # @param trim_mode [String] ignored: it always works like "%"
      def initialize(source, trim_mode: "%")
        @source = source
      end

      # @param context [HighLine::TemplateRenderer] who answers to the calls
      # @return [String] the rendered template
      def result(context)
        output = +""
        Portable::ERBParser.new(@source).parse.each do |part|
          case part.kind
          when :text
            output << part.content
          when :expression
            output << Expression.new(part.content, context).evaluate.to_s
          else
            unless part.content.strip.empty?
              raise NotImplementedError,
                    "template code is not supported: #{part.content}"
            end
          end
        end
        output
      end

      # Parses and evaluates the code of one tag.
      class Expression
        ESCAPES = {
          "n" => "\n", "t" => "\t", "e" => "\e", "r" => "\r", "s" => " ",
          "a" => "\a", "b" => "\b", "0" => "\0"
        }.freeze

        CLOSERS = { "(" => ")", "[" => "]" }.freeze

        def initialize(code, context)
          @code = code
          @context = context
          @position = 0
        end

        # @return [Object] the value of the whole expression
        def evaluate
          result = sum
          skip_spaces
          unsupported unless @position >= @code.size
          result
        end

        private

        def sum
          result = primary
          skip_spaces
          while peek == "+"
            advance
            result = result.to_s + primary.to_s
            skip_spaces
          end
          result
        end

        def primary
          skip_spaces
          char = peek

          case char
          when "'"      then single_quoted
          when '"'      then double_quoted
          when ":"      then symbol
          when "["      then arguments("[")
          when "("      then group
          when /[0-9-]/ then integer
          when /[A-Z]/  then constant(word)
          when /[a-z_]/ then call(word)
          else unsupported
          end
        end

        def group
          advance
          result = sum
          skip_spaces
          unsupported unless peek == ")"
          advance
          result
        end

        def symbol
          advance
          return double_quoted.to_sym if peek == '"'
          return single_quoted.to_sym if peek == "'"

          word.to_sym
        end

        def integer
          negative = peek == "-"
          advance if negative
          digits = word
          unsupported unless digits.match?(/\A[0-9]+\z/)
          negative ? -digits.to_i : digits.to_i
        end

        def word
          start = @position
          advance while peek.match?(/\w/)
          unsupported if start == @position
          @code[start, @position - start].to_s
        end

        def single_quoted
          advance
          result = +""
          until peek == "'"
            if peek == "\\" && ["\\", "'"].include?(@code[@position + 1].to_s)
              advance
            end
            result << take
          end
          advance
          result
        end

        def double_quoted
          advance
          result = +""
          until peek == '"'
            char = take
            if char == "\\"
              result << escaped
            elsif char == "#" && peek == "{"
              result << interpolated
            else
              result << char
            end
          end
          advance
          result
        end

        def escaped
          char = take
          return unicode if char == "u"

          unsupported if char.match?(/[xcCM1-7]/)
          ESCAPES.fetch(char, char)
        end

        def unicode
          braces = peek == "{"
          advance if braces
          digits = +""
          digits << take while peek.match?(/\h/) && (braces || digits.size < 4)
          unsupported if digits.empty?
          advance if braces
          [digits.to_i(16)].pack("U")
        end

        def interpolated
          advance
          result = sum.to_s
          skip_spaces
          unsupported unless peek == "}"
          advance
          result
        end

        # The values between parentheses or brackets.
        def arguments(opener)
          closer = CLOSERS.fetch(opener)
          values = []
          advance
          skip_spaces
          until peek == closer
            values << sum
            skip_spaces
            if peek == ","
              advance
              skip_spaces
            elsif peek != closer
              unsupported
            end
          end
          advance
          values
        end

        # The values of a call without parentheses.
        def bare_arguments
          values = [sum]
          while peek == ","
            advance
            values << sum
          end
          values
        end

        def constant(name)
          style_name = name.downcase
          wants_style = style_name.end_with?("_style")
          style_name = style_name[0..-7].to_s if wants_style
          style = HighLine.Style(style_name.to_sym)
          wants_style ? style : style.code
        end

        def call(name)
          case name
          when "true"  then return true
          when "false" then return false
          when "nil"   then return nil
          end

          args = []
          if %w[color list].include?(name)
            skip_spaces
            args = peek == "(" ? arguments("(") : bare_arguments
          end

          case name
          when "color"       then color(args)
          when "list"        then list(args)
          when "key"         then @context.key
          when "menu"        then @context.menu
          when "header"      then @context.header
          when "prompt"      then @context.prompt
          when "answer"      then @context.answer
          when "answer_type" then @context.answer_type
          else unsupported
          end
        end

        def color(args)
          @context.color(args[0].to_s, *args.drop(1))
        end

        def list(args)
          @context.list(args[0], args[1] || :rows, args[2])
        end

        def peek
          @code[@position].to_s
        end

        def take
          unsupported if @position >= @code.size
          char = peek
          advance
          char
        end

        def advance
          @position += 1
        end

        def skip_spaces
          advance while peek.match?(/\s/) ||
                        (peek == "\\" && @code[@position + 1] == "\n")
        end

        def unsupported
          raise NotImplementedError, "template code is not supported: #{@code}"
        end
      end
    end
  end
end
