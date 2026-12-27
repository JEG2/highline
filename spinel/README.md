# HighLine for Spinel

HighLine is also a package for [Spinel](https://github.com/matz/spinel), the
ahead-of-time Ruby compiler. It uses the same `lib/` of the RubyGem. It was
tested with the revision f98b7ba3 (2026-12-27) on Linux and macOS. The release
2026.12.22.1 does not work. Spinel changes fast, so other revisions may behave
differently.

## Installation

```sh
spin add highline --git https://github.com/JEG2/highline
```

```ruby
require "highline"

cli = HighLine.new
name = cli.ask("Name?  ") { |q| q.default = "Ann" }
cli.say("Hello, <%= color('#{name}', :green) %>!")
```

`highline/import` and `highline/simulate` are available too.

## Differences from the RubyGem

* There is no `eval`, so the templates are limited to `<%= %>` with calls to
  `color`, `list`, `key`, `menu`, `header`, `prompt`, `answer` and
  `answer_type`, literals, style constants and `+`. Anything else raises
  `NotImplementedError`. See `HighLine::Spinel::ERB`.
* `q.readline = true` reads the line without edition and auto-completion,
  because there is no Reline.
* Colors like `HighLine::RGB_FF0000` and `string.rgb_ff0000` depend on
  `const_missing` and `method_missing`. Use `:rgb_ff0000` or
  `string.rgb("ff0000")`. In templates, `RGB_FF0000` works.
* `HighLine.colorize_strings` does not exist. Use `HighLine::String`.
* The terminal modes are changed by the `stty` command.

## Development

`lib/highline.rb` loads `lib/highline/spinel.rb` instead of the files that
Spinel can not compile. What is also useful to mruby is in
`lib/highline/portable`.

Spinel needs to know every constant and method when it compiles. The ones that
HighLine computes at load time are written in `lib/highline/spinel` by
`rake spinel:generate`. The tests of the gem fail if they are out of date.

```sh
SPINEL=path/to/spinel rake spinel:test
```

It compiles the programs of `test/portable` and compares their output to the
output on CRuby. `spin test` does not work here, because it would compile the
Minitest files of `test/`.
