# Jekyll Markdown plugin

[![Ruby](https://github.com/bangseongbeom/jekyll-markdown/actions/workflows/main.yml/badge.svg)](https://github.com/bangseongbeom/jekyll-markdown/actions/workflows/main.yml)
[![Ruby Code Style](https://img.shields.io/badge/code_style-standard-brightgreen.svg)](https://github.com/standardrb/standard)
[![Gem Version](https://badge.fury.io/rb/jekyll-markdown.svg)](https://badge.fury.io/rb/jekyll-markdown)

A Jekyll plugin that publishes the Markdown source of each page next to its HTML.

Copies the source of every Markdown page, post and collection document into the built site next to its HTML, such as `/about.md` beside `/about.html`, and exposes that URL to Liquid as `page.markdown_url`.

## Installation

Add the gem to your site's `Gemfile`:

```ruby
group :jekyll_plugins do
  gem "jekyll-markdown"
end
```

Then add it to the plugins in your site's `_config.yml`:

```yaml
plugins:
  - jekyll-markdown
```

## Usage

Build your site as usual. There is nothing to configure. Each Markdown file gets a copy whose URL follows the page's:

| Page URL                | Markdown URL           |
| ----------------------- | ---------------------- |
| `/about.html`           | `/about.md`            |
| `/1970/01/01/post.html` | `/1970/01/01/post.md`  |
| `/1970/01/01/post`      | `/1970/01/01/post.md`  |
| `/about/`               | `/about/index.md`      |

The copy is the source file byte for byte, front matter included. Any extension listed in `markdown_ext` counts as Markdown, but the copy is always served as `.md`.

To link to it from a layout, use `page.markdown_url`. Like `page.url`, it does not include `baseurl`, so pass it through `relative_url` or `absolute_url`.

To add a link to the `<head>`:

```liquid
{% if page.markdown_url %}
  <link rel="alternate" type="text/markdown" href="{{ page.markdown_url | relative_url }}">
{% endif %}
```

To show a link on the page:

```liquid
{% if page.markdown_url %}
  <a href="{{ page.markdown_url | relative_url }}">View as Markdown</a>
{% endif %}
```

`page.markdown_url` is not set, and no copy is made, for:

- pages that are not Markdown, such as `.html` files;
- documents in collections with `output: false`;
- pages that other plugins generate without a source file.

jekyll-markdown runs after [jekyll-relative-links](https://github.com/benbalter/jekyll-relative-links), so links in your HTML pages still point to HTML pages, while the Markdown copies keep their links as written.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/bangseongbeom/jekyll-markdown. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/bangseongbeom/jekyll-markdown/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the jekyll-markdown project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/bangseongbeom/jekyll-markdown/blob/main/CODE_OF_CONDUCT.md).
