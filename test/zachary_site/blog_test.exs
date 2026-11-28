defmodule ZacharySite.BlogTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Blog

  test "loads all compiled markdown posts sorted newest first" do
    posts = Blog.all_posts()
    assert length(posts) == 3

    [first, second, third] = posts
    assert Date.compare(first.date, second.date) == :gt
    assert Date.compare(second.date, third.date) == :gt
    assert first.id == "building-effortless-time-clock"
    assert first.date == ~D[2026-11-27]
    assert second.id == "self-hosting-rustdesk-docker-firewall-checklist"
    assert second.description == "A short guide for running RustDesk on docker."
    assert third.id == "setting-up-a-linux-vm-on-a-google-pixel-8"
    assert third.date == ~D[2026-11-15]
  end

  test "returns expected tags and filters posts by tag and query" do
    tags = Blog.all_tags()
    assert "devops" in tags
    assert "sysadmin" in tags
    assert "linux" in tags
    assert "android" in tags
    assert "projects" in tags
    assert "product" in tags
    assert "saas" in tags

    assert length(Blog.get_posts_by_tag("devops")) == 1
    assert length(Blog.get_posts_by_tag("linux")) == 1
    assert length(Blog.get_posts_by_tag("projects")) == 1
    assert length(Blog.search_posts("all", "Pixel 8")) == 1
    assert length(Blog.search_posts("all", "Effortless Time Clock")) == 1
    assert Blog.search_posts("devops", "Pixel 8") == []
  end

  test "raises NotFoundError with 404 status for unknown post id" do
    assert_raise ZacharySite.Blog.NotFoundError, fn ->
      Blog.get_post_by_id!("does-not-exist")
    end
  end
end
