# HighLine for mruby

HighLine is also a mrbgem. It uses the same `lib/` of the RubyGem, plus the
C code of this directory. It was tested with mruby 4.1.1 on Linux and macOS.

## Installation

Add HighLine to your build configuration:

```ruby
MRuby::Build.new do |conf|
  conf.toolchain
  conf.gembox "default"
  conf.gem github: "JEG2/highline"
end
```

There is no `require` on mruby, so HighLine is always loaded:

```ruby
cli = HighLine.new
name = cli.ask("Name?  ") { |q| q.default = "Ann" }
cli.say("Hello, <%= color('#{name}', :green) %>!")
```

The gem of `mruby/import` is the equivalent of `require "highline/import"`.
It defines `ask`, `agree`, `choose` and `say` as global methods:

```ruby
conf.gem "path/to/highline"
conf.gem "path/to/highline/mruby/import"
```

## Differences from the RubyGem

* Templates need `mruby-eval`, which is a dependency. They support the same
  tags as ERB with `trim_mode: "%"`.
* `q.readline = true` reads the line without edition and auto-completion,
  because there is no Reline.
* The answer type `Pathname` does not exist, and `Date` only if you add a gem
  for it. `File` works, and `q.glob` supports `*`, `?`, `[]` and `{}` inside
  of one directory.
* Ctrl-C raises `HighLine::Interrupt` while the echo is off. mruby has no
  `Interrupt`.
* Define `MRB_UTF8_STRING` in your build to edit and wrap text that is not
  ASCII. Without it, mruby counts bytes instead of characters.
* On Windows there is no way to turn the echo off, so passwords are shown.

## Development

`mrbgem.rake` lists the files that are compiled. The ones of
`lib/highline/mruby` replace what does not exist on mruby, and
`lib/highline/portable` has what other implementations can use too.

```sh
MRUBY_ROOT=path/to/mruby rake mruby:test
```

It builds mruby with `mruby/build_config.rb`, runs the tests of `mruby/test`
and compares the output of `test/portable` to the output on CRuby.
