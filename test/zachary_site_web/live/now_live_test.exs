defmodule ZacharySiteWeb.NowLiveTest do
  use ZacharySiteWeb.ConnCase

  import Phoenix.LiveViewTest

  alias ZacharySite.Projects

  test "GET /now mounts LiveView and renders recent projects, blog posts, and personal card", %{
    conn: conn
  } do
    recent = Projects.recently_touched(2)
    assert Enum.map(recent, & &1.slug) == ["effortless-time-clock", "restaurant-journal"]

    conn = get(conn, ~p"/now")
    body = html_response(conn, 200)
    assert body =~ ~s(rel="canonical" href="https://zacharydarland.com/now")

    {:ok, _view, html} = live(conn, ~p"/now")
    assert html =~ "What I am focused on right now"
    assert html =~ "Effortless Time Clock"
    assert html =~ ~s(href="/blog/building-effortless-time-clock")
    assert html =~ "Restaurant Journal (Working Title)"
    assert html =~ "Building a Restaurant Journal App for Android"
    assert html =~ ~s(href="/blog/building-a-restaurant-journal-android-app")
    assert html =~ "Corgi Time: An Interactive Dog Park Theme for the Site"
    assert html =~ ~s(href="/blog/introducing-corgi-time-theme")
    assert html =~ "Chilling out with my wife and our corgis watching Nosotros Los Guapos"
  end
end
