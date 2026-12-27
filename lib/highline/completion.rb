# coding: utf-8

class HighLine
  # Finds the choice that an abbreviated answer stands for.
  # It follows the rules of OptionParser::Completion.
  module Completion
    # @param choices [Array<String, Symbol, Regexp>] possible answers
    # @param key [String] what the user has typed
    # @return [Array(String, Object)] the key and the choice it matches
    # @return [nil] if there is no match
    # @raise [ArgumentError] if the key is ambiguous
    def self.complete(choices, key)
      pattern = abbreviation_pattern(key)
      found = choices.select { |choice| match?(choice, key, pattern) }
      return if found.empty?

      found = found.sort_by { |choice| name_of(choice).size }
      best = found.first
      found.drop(1).each do |choice|
        next if choice == best || name_of(choice).start_with?(name_of(best))

        raise ArgumentError, "ambiguous choice: #{key}"
      end

      [key, best]
    end

    # Every word of the key may be abbreviated ("a-b" matches "apple-bar").
    def self.abbreviation_pattern(key)
      Regexp.new('\A' + Regexp.escape(key).gsub(/\w+\b/) { |word| word + '\w*' })
    end

    def self.match?(choice, key, pattern)
      if choice.is_a?(Regexp)
        choice.match?(key)
      else
        pattern.match?(choice.to_s)
      end
    end

    # A Regexp has no name, as in OptionParser::Completion.
    def self.name_of(choice)
      choice.is_a?(Regexp) ? "" : choice.to_s
    end
  end
end
