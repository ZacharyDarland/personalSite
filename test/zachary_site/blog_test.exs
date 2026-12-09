defmodule ZacharySite.BlogTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Blog

  test "loads all compiled markdown posts sorted newest first" do
    posts = Blog.all_posts()
    assert length(posts) == 7

    [first, second, third, fourth, fifth, sixth, seventh] = posts
    assert Date.compare(first.date, second.date) == :eq
    assert Date.compare(second.date, third.date) == :gt
    assert Date.compare(third.date, fourth.date) == :gt
    assert Date.compare(fourth.date, fifth.date) == :gt
    assert Date.compare(fifth.date, sixth.date) == :gt
    assert Date.compare(sixth.date, seventh.date) == :gt
    assert first.id == "effortless-time-clock-document-form-filling"
    assert first.date == ~D[2026-12-05]
    assert second.id == "restaurant-journal-nearby-locations-working"
    assert second.date == ~D[2026-12-05]
    assert third.id == "building-a-restaurant-journal-android-app"
    assert third.date == ~D[2026-12-01]
    assert fourth.id == "introducing-corgi-time-theme"
    assert fourth.date == ~D[2026-11-28]
    assert fifth.id == "building-effortless-time-clock"
    assert fifth.date == ~D[2026-11-27]
    assert sixth.id == "self-hosting-rustdesk-docker-firewall-checklist"
    assert sixth.description == "A short guide for running RustDesk on docker."
    assert seventh.id == "setting-up-a-linux-vm-on-a-google-pixel-8"
    assert seventh.date == ~D[2026-11-15]
  end

  test "returns expected tags and filters posts by tag and query" do
    tags = Blog.all_tags()
    assert "devops" in tags
    assert "sysadmin" in tags
    assert "linux" in tags
    assert "android" in tags
    assert "mobile" in tags
    assert "projects" in tags
    assert "product" in tags
    assert "saas" in tags
    assert "site" in tags
    assert "design" in tags
    assert "javascript" in tags

    assert length(Blog.get_posts_by_tag("devops")) == 1
    assert length(Blog.get_posts_by_tag("linux")) == 1
    assert length(Blog.get_posts_by_tag("projects")) == 4
    assert length(Blog.search_posts("all", "Pixel 8")) == 1
    assert length(Blog.search_posts("all", "Effortless Time Clock")) == 2
    assert length(Blog.search_posts("all", "Corgi Time")) == 1
    assert length(Blog.search_posts("all", "Restaurant Journal")) == 2
    assert Blog.search_posts("devops", "Pixel 8") == []
  end

  test "raises NotFoundError with 404 status for unknown post id" do
    assert_raise ZacharySite.Blog.NotFoundError, fn ->
      Blog.get_post_by_id!("does-not-exist")
    end
  end
end
