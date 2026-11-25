defmodule ZacharySite.BlogTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Blog

  test "loads compiled markdown post" do
    posts = Blog.all_posts()
    assert length(posts) == 1

    [post] = posts
    assert post.id == "self-hosting-rustdesk-docker-firewall-checklist"
    assert post.description == "A short guide for running RustDesk on docker."
  end

  test "returns expected tags and filters posts by tag and query" do
    tags = Blog.all_tags()
    assert "devops" in tags
    assert "sysadmin" in tags
    refute "edtech" in tags

    assert length(Blog.get_posts_by_tag("devops")) == 1
    assert length(Blog.search_posts("all", "RustDesk")) == 1
    assert Blog.search_posts("devops", "nonexistent") == []
  end

  test "raises NotFoundError with 404 status for unknown post id" do
    assert_raise ZacharySite.Blog.NotFoundError, fn ->
      Blog.get_post_by_id!("does-not-exist")
    end
  end
end
