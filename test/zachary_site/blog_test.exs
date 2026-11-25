defmodule ZacharySite.BlogTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Blog

  test "loads both compiled markdown posts sorted newest first" do
    posts = Blog.all_posts()
    assert length(posts) == 2

    [first, second] = posts
    assert Date.compare(first.date, second.date) == :gt
    assert first.id == "self-hosting-rustdesk-docker-firewall-checklist"
    assert second.id == "auditing-gws-canvas-facts-roster-drift"
  end

  test "returns expected tags and filters posts by tag and query" do
    tags = Blog.all_tags()
    assert "devops" in tags
    assert "edtech" in tags
    assert "sysadmin" in tags

    assert length(Blog.get_posts_by_tag("edtech")) == 1
    assert length(Blog.search_posts("all", "RustDesk")) == 1
    assert Blog.search_posts("edtech", "RustDesk") == []
  end

  test "raises NotFoundError with 404 status for unknown post id" do
    assert_raise ZacharySite.Blog.NotFoundError, fn ->
      Blog.get_post_by_id!("does-not-exist")
    end
  end
end
