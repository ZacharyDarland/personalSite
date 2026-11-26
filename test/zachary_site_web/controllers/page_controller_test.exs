defmodule ZacharySiteWeb.PageControllerTest do
  use ZacharySiteWeb.ConnCase

  alias ZacharySite.Projects

  test "GET /now renders recent projects and recent blog posts dynamically", %{conn: conn} do
    recent = Projects.recently_touched(2)
    assert Enum.map(recent, & &1.slug) == ["restaurant-journal", "dns-email-hygiene-checker"]

    conn = get(conn, ~p"/now")
    body = html_response(conn, 200)
    assert body =~ "What I am focused on right now"
    assert body =~ ~s(rel="canonical" href="https://zacharydarland.com/now")
    assert body =~ "Restaurant Journal (Working Title)"
    assert body =~ "DNS &amp; Email Hygiene Checker"
    assert body =~ "Self-Hosting RustDesk With Docker Compose"
    assert body =~ "A short guide for running RustDesk on docker."
    assert body =~ ~s(href="/blog/self-hosting-rustdesk-docker-firewall-checklist")
    refute body =~ "Running zacharydarland.com on Elixir/Phoenix LiveView"
    refute body =~ "Documenting tricky DevOps, security, and sysadmin fixes"
  end
end
