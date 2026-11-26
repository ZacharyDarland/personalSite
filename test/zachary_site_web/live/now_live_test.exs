defmodule ZacharySiteWeb.NowLiveTest do
  use ZacharySiteWeb.ConnCase

  import Phoenix.LiveViewTest

  alias ZacharySite.Projects

  test "GET /now mounts LiveView and renders recent projects, blog posts, and personal card", %{
    conn: conn
  } do
    recent = Projects.recently_touched(2)
    assert Enum.map(recent, & &1.slug) == ["restaurant-journal", "dns-email-hygiene-checker"]

    conn = get(conn, ~p"/now")
    body = html_response(conn, 200)
    assert body =~ ~s(rel="canonical" href="https://zacharydarland.com/now")

    {:ok, _view, html} = live(conn, ~p"/now")
    assert html =~ "What I am focused on right now"
    assert html =~ "Restaurant Journal (Working Title)"
    assert html =~ "DNS &amp; Email Hygiene Checker"
    assert html =~ "Self-Hosting RustDesk With Docker Compose"
    assert html =~ "A short guide for running RustDesk on docker."
    assert html =~ ~s(href="/blog/self-hosting-rustdesk-docker-firewall-checklist")
    assert html =~ "Setting up a usable Linux VM on a Google Pixel 8"
    assert html =~ ~s(href="/blog/setting-up-a-usable-linux-vm-on-a-google-pixel-8")
    assert html =~ "Chilling out with my wife and our corgis watching Nosotros Los Guapos"
  end
end
