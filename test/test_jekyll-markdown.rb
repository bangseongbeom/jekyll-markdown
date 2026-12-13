# frozen_string_literal: true

require "test_helper"

class TestJekyllMarkdown < Minitest::Test
  PAGE = <<~MARKDOWN
    ---
    title: About
    ---

    # About
  MARKDOWN

  def setup
    @source = Dir.mktmpdir("jekyll-markdown-source")
    @destination = Dir.mktmpdir("jekyll-markdown-destination")
  end

  def teardown
    FileUtils.remove_entry(@source)
    FileUtils.remove_entry(@destination)
  end

  def test_copies_page_source_verbatim
    write_source("about.md", PAGE)

    build.process

    assert_equal PAGE, read_output("about.md")
  end

  def test_follows_post_url
    write_source("_posts/1970-01-01-post.md", PAGE)

    build.process

    assert_equal PAGE, read_output("1970/01/01/post.md")
  end

  def test_appends_md_to_extensionless_urls
    write_source("_posts/1970-01-01-post.md", PAGE)

    build("permalink" => "/:title").process

    assert_equal PAGE, read_output("post.md")
  end

  def test_uses_index_md_for_urls_ending_in_slash
    write_source("about.md", PAGE)

    build("permalink" => "pretty").process

    assert_equal PAGE, read_output("about/index.md")
  end

  def test_exposes_markdown_url_to_liquid
    write_source("_layouts/default.html", "markdown_url={{ page.markdown_url }}")
    write_source("about.md", "---\nlayout: default\n---\n")

    build.process

    assert_equal "markdown_url=/about.md", read_output("about.html")
  end

  def test_recognizes_markdown_extension
    write_source("notes.markdown", PAGE)

    build.process

    assert_equal PAGE, read_output("notes.md")
  end

  def test_ignores_non_markdown_pages
    write_source("index.html", "---\n---\nmarkdown_url={{ page.markdown_url }}")

    build.process

    assert_equal "markdown_url=", read_output("index.html")
    refute_output_exists "index.md"
  end

  def test_copies_collection_documents
    write_source("_recipes/pasta.md", PAGE)

    build("collections" => {"recipes" => {"output" => true}}).process

    assert_equal PAGE, read_output("recipes/pasta.md")
  end

  def test_skips_collections_without_output
    write_source("_recipes/pasta.md", PAGE)

    build("collections" => {"recipes" => {"output" => false}}).process

    refute_output_exists "recipes/pasta.md"
  end

  def test_supports_collections_dir
    write_source("collections/_posts/1970-01-01-post.md", PAGE)

    build("collections_dir" => "collections").process

    assert_equal PAGE, read_output("1970/01/01/post.md")
  end

  def test_skips_virtual_pages
    site = build
    site.read
    site.generate
    site.pages << Jekyll::PageWithoutAFile.new(site, site.source, "", "virtual.md")
    site.render
    site.write

    assert_output_exists "virtual.html"
    refute_output_exists "virtual.md"
  end

  private

  def build(config = {})
    Jekyll::Site.new(
      Jekyll.configuration(
        {"source" => @source, "destination" => @destination, "quiet" => true}.merge(config)
      )
    )
  end

  def write_source(path, content)
    path = File.join(@source, path)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
  end

  def read_output(path)
    File.read(File.join(@destination, path))
  end

  def assert_output_exists(path)
    assert File.file?(File.join(@destination, path)), "Expected #{path} in the output"
  end

  def refute_output_exists(path)
    refute File.exist?(File.join(@destination, path)), "Expected no #{path} in the output"
  end
end
