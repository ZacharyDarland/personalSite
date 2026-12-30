defmodule ZacharySite.BlogTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Blog

  test "loads all compiled markdown posts sorted newest first" do
    posts = Blog.all_posts()
    assert length(posts) == 9

    [first, second, third, fourth, fifth, sixth, seventh, eighth, ninth] = posts
    assert Date.compare(first.date, second.date) == :gt
    assert Date.compare(second.date, third.date) == :gt
    assert Date.compare(third.date, fourth.date) == :eq
    assert Date.compare(fourth.date, fifth.date) == :gt
    assert Date.compare(fifth.date, sixth.date) == :gt
    assert Date.compare(sixth.date, seventh.date) == :gt
    assert Date.compare(seventh.date, eighth.date) == :gt
    assert Date.compare(eighth.date, ninth.date) == :gt
    assert first.id == "optimizing-site-themes-for-older-hardware"
    assert first.date == ~D[2026-12-30]
    assert second.id == "signing-up-for-google-play-and-apple-app-store"
    assert second.date == ~D[2026-12-10]
    assert third.id == "effortless-time-clock-document-form-filling"
    assert third.date == ~D[2026-12-05]
    assert fourth.id == "restaurant-journal-nearby-locations-working"
    assert fourth.date == ~D[2026-12-05]
    assert fifth.id == "building-a-restaurant-journal-android-app"
    assert fifth.date == ~D[2026-12-01]
    assert sixth.id == "introducing-corgi-time-theme"
    assert sixth.date == ~D[2026-11-28]
    assert seventh.id == "building-effortless-time-clock"
    assert seventh.date == ~D[2026-11-27]
    assert eighth.id == "self-hosting-rustdesk-docker-firewall-checklist"
    assert eighth.description == "A short guide for running RustDesk on docker."
    assert eighth.cross_post_target == nil
    assert ninth.id == "setting-up-a-linux-vm-on-a-google-pixel-8"
    assert ninth.date == ~D[2026-11-15]
  end

  test "returns expected tags, suggests tags from queries, and filters posts" do
    tags = Blog.all_tags()
    assert "devops" in tags
    assert "sysadmin" in tags
    assert "linux" in tags
    assert "android" in tags
    assert "ios" in tags
    assert "mobile" in tags
    assert "projects" in tags
    assert "elixir" in tags
    assert "typescript" in tags

    assert Blog.suggest_tags("") == []
    assert "android" in Blog.suggest_tags("and")
    assert "android" in Blog.suggest_tags("#and")
    refute "android" in Blog.suggest_tags("and", "android")

    assert length(Blog.get_posts_by_tag("devops")) == 1
    assert length(Blog.get_posts_by_tag("linux")) == 1
    assert length(Blog.get_posts_by_tag("projects")) == 5
    assert length(Blog.search_posts("all", "Pixel 8")) == 1
    assert length(Blog.search_posts("all", "#linux")) == 1
    assert length(Blog.search_posts("all", "Effortless Time Clock")) == 2
    assert length(Blog.search_posts("all", "Corgi Time")) == 1
    assert length(Blog.search_posts("all", "Restaurant Journal")) == 3
    assert Blog.search_posts("devops", "Pixel 8") == []
  end

  test "computes adjacent newer and older posts" do
    posts = Blog.all_posts()
    first = hd(posts)
    second = Enum.at(posts, 1)
    last = List.last(posts)

    assert %{newer: nil, older: ^second} = Blog.adjacent_posts(first.id)
    assert %{newer: ^first, older: older} = Blog.adjacent_posts(second.id)
    assert older.id == Enum.at(posts, 2).id
    assert %{newer: newer, older: nil} = Blog.adjacent_posts(last.id)
    assert newer.id == Enum.at(posts, length(posts) - 2).id
  end

  test "compiles heading anchors, language badges, syntax highlighting, and fixes editorial bugs" do
    rustdesk = Blog.get_post_by_id!("self-hosting-rustdesk-docker-firewall-checklist")
    assert rustdesk.body =~ ~s(class="heading-anchor")
    assert rustdesk.body =~ ~s(data-lang="yaml")
    assert rustdesk.body =~ ~s(data-lang="bash")
    assert rustdesk.body =~ ~s(<span class="nt">services</span>)
    assert rustdesk.body =~ ~s(<span class="nb">sudo</span>)

    etc = Blog.get_post_by_id!("effortless-time-clock-document-form-filling")
    assert etc.body =~ ~s(data-lang="elixir")
    assert etc.body =~ "HKDF-SHA-256"

    rj = Blog.get_post_by_id!("restaurant-journal-nearby-locations-working")
    assert rj.body =~ ~s(data-lang="typescript")
    assert rj.body =~ "detectRequestIdRef"

    pixel = Blog.get_post_by_id!("setting-up-a-linux-vm-on-a-google-pixel-8")
    matches = Regex.scan(~r/The podroid documentation specified/, pixel.body)
    assert length(matches) == 1
  end

  test "filters posts published within a rolling day window" do
    posts = Blog.posts_within_days(7, ~D[2026-12-17])
    assert Enum.map(posts, & &1.id) == ["signing-up-for-google-play-and-apple-app-store"]

    wider = Blog.posts_within_days(12, ~D[2026-12-17])
    assert "effortless-time-clock-document-form-filling" in Enum.map(wider, & &1.id)
    assert "restaurant-journal-nearby-locations-working" in Enum.map(wider, & &1.id)

    assert Blog.posts_within_days(7, ~D[2026-12-25]) == []
  end

  test "raises NotFoundError with 404 status for unknown post id" do
    assert_raise ZacharySite.Blog.NotFoundError, fn ->
      Blog.get_post_by_id!("does-not-exist")
    end
  end
end
