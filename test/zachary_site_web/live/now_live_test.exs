defmodule ZacharySiteWeb.NowLiveTest do
  use ZacharySiteWeb.ConnCase

  import Phoenix.LiveViewTest

  alias ZacharySite.Blog
  alias ZacharySite.Projects

  test "GET /now mounts LiveView and renders in-progress projects, last-week posts, and personal card without old homepage header",
       %{conn: conn} do
    in_progress = Projects.in_progress_projects()
    assert Enum.map(in_progress, & &1.slug) == ["restaurant-journal", "effortless-time-clock"]
    assert Enum.all?(in_progress, &(&1.status == :in_progress))

    latest_date = hd(Blog.all_posts()).date

    conn = get(conn, ~p"/now")
    body = html_response(conn, 200)
    assert body =~ ~s(rel="canonical" href="https://zacharydarland.com/now")
    assert body =~ ">Now · Zachary Darland</title>"

    {:ok, view, html} = live(conn, ~p"/now")

    assert has_element?(
             view,
             ~s(#now-last-updated time[datetime="#{Date.to_iso8601(latest_date)}"]),
             Calendar.strftime(latest_date, "%B %-d, %Y")
           )

    refute html =~ "Updated November 2026"
    assert html =~ "What I am focused on right now"
    assert has_element?(view, "#now-focus-hero")
    assert has_element?(view, "#now-focus-grid")
    assert has_element?(view, "#now-in-progress-projects")
    assert has_element?(view, "#now-weekly-posts")
    assert has_element?(view, "#newsletter-now-form")

    # Old homepage name/header card is removed from /now
    refute has_element?(view, "#now-home-snapshot")
    refute html =~ "Running IT systems by day and shipping small software projects at night"

    # Dynamically lists every project marked :in_progress (and excludes :live tools like DNS checker)
    assert has_element?(
             view,
             ~s(#now-in-progress-projects a[href="/projects/effortless-time-clock"])
           )

    assert has_element?(
             view,
             ~s(#now-in-progress-projects a[href="/projects/restaurant-journal"])
           )

    refute has_element?(
             view,
             ~s(#now-in-progress-projects a[href="/projects/dns-email-hygiene-checker"])
           )

    # Dynamically shows posts published within the last 7 days (or clean empty state if none)
    weekly_posts = Blog.posts_within_days(7)

    if weekly_posts == [] do
      assert html =~ "No new posts published in the last 7 days."
    else
      for post <- weekly_posts do
        assert has_element?(view, ~s(#now-weekly-posts a[href="/blog/#{post.id}"]))
      end
    end

    # Posts older than 7 days are excluded from the weekly section
    refute has_element?(
             view,
             ~s(#now-weekly-posts a[href="/blog/setting-up-a-linux-vm-on-a-google-pixel-8"])
           )

    assert html =~ "Chilling out with my wife and our corgis watching Nosotros Los Guapos"
  end
end
