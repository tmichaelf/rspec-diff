# frozen_string_literal: true

require_relative "lib/rspec/diff/version"

Gem::Specification.new do |s|
  s.name                  = "rspec-diff"
  s.version               = Rspec::Diff::VERSION
  s.authors               = ["Michael Fretts"]
  s.email                 = [""]

  s.summary               = "Run only changed RSpec files and copy formatted output"
  s.description           = "Detects changed files via git, maps to related specs, runs them, and copies GitHub-formatted output to the clipboard."
  s.homepage              = "https://github.com/tmichaelf/rspec-diff"
  s.license               = "MIT"

  s.files                 = Dir["lib/**/*", "exe/*", "README.md", "LICENSE*"].sort
  s.bindir                = "exe"
  s.executables           = ["rspec-diff"]
  s.require_paths         = ["lib"]
  s.required_ruby_version = ">= 2.7"

  s.add_runtime_dependency "clipboard", "~> 1.0"
  s.add_runtime_dependency "activesupport", ">= 6.0", "< 8.0"
end


