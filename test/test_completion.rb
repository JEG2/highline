#!/usr/bin/env ruby
# coding: utf-8

require "test_helper"
require "optparse"

class TestCompletion < Minitest::Test
  CHOICES = [
    %w[load save quit],
    %w[save save_as saver],
    %w[sample save],
    %w[apple-banana apple-berry grape],
    %w[1 2 10 11 load],
    [:symbol, :sym, "other"],
    ["Same", "Same"],
    ["a b", "a c", "A b"],
    [/\d+/, "12a", "x"],
    []
  ].freeze

  KEYS = ["", "s", "sa", "sav", "save", "save_", "S", "l", "q", "a-b", "a-ba",
          "apple", "1", "10", "sym", "symb", "a b", "a", "12", "x", "z", "."]
         .freeze

  # OptionParser is the reference implementation.
  def optparse_complete(choices, key)
    choices.dup.extend(OptionParser::Completion).complete(key)
  rescue ArgumentError
    :ambiguous
  end

  def highline_complete(choices, key)
    HighLine::Completion.complete(choices, key)
  rescue ArgumentError => e
    assert_match(/ambiguous/, e.message)
    :ambiguous
  end

  def test_same_results_as_optparse
    CHOICES.each do |choices|
      KEYS.each do |key|
        expected = optparse_complete(choices, key)
        actual = highline_complete(choices, key)
        message = "choices: #{choices.inspect}, key: #{key.inspect}"

        if expected.nil?
          assert_nil actual, message
        else
          assert_equal expected, actual, message
        end
      end
    end
  end
end
