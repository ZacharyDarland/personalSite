defmodule ZacharySiteWeb.NowLiveTest do
  use ZacharySiteWeb.ConnCase

  import Phoenix.LiveViewTest

  alias ZacharySite.Blog
  alias ZacharySite.Projects

  test "GET /now mounts LiveView and renders recent projects, blog posts, and personal card", %{
    conn: conn
  } do
    recent = Projects.recently_touched(2)
    assert Enum.map(recent, & &1.slug) == ["restaurant-journal", "effortless-time-clock"]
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
    assert html =~ "Effortless Time Clock"
    assert html =~ ~s(href="/projects/effortless-time-clock")
    assert html =~ "Restaurant Journal"
    assert html =~ ~s(href="/projects/restaurant-journal")

    assert html =~
             "Signing Up an App for Google Play and the Apple App Store: The Solo Dev Checklist"

    assert html =~ ~s(href="/blog/signing-up-for-google-play-and-apple-app-store")

    assert html =~
             "Effortless Time Clock Update: Import, Fill, and Save Documents in One Clean Swoop"

    assert html =~ "Chilling out with my wife and our corgis watching Nosotros Los Guapos"
  end
end
