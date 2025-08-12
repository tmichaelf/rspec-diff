## rspec-diff

Run only changed RSpec files and copy GitHub-formatted output to the clipboard.

### Install

- From source:

```bash
gem build rspec-diff.gemspec
gem install ./rspec-diff-0.1.0.gem
```

### Usage

From your Rails/RSpec project root:

```bash
rspec-diff
```

It will:

- Detect changed files via git
- Map to related specs if you changed `app/` files
- Run the specs with `-fd`
- Copy the output wrapped in a fenced code block to your clipboard

### Notes

- Requires `bundle exec rspec` to be available in the project.
- Uses ActiveSupport inflections for mapping (`String#classify`).


