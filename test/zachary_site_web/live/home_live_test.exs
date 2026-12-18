defmodule ZacharySiteWeb.HomeLiveTest do
  use ZacharySiteWeb.ConnCase

  import Phoenix.LiveViewTest

  test "GET / surfaces /now at the top and powers reactive hero, bento, showcase, and post filters",
       %{conn: conn} do
    raw_html = conn |> get(~p"/") |> html_response(200)
    assert raw_html =~ ~s(id="site-command-palette")
    assert raw_html =~ ~s(id="open-command-palette-btn")
    assert raw_html =~ ~s(data-cmd-theme="corgi")
    assert raw_html =~ ~s(data-cmd-theme="aquarium")

    {:ok, view, html} = live(conn, ~p"/")

    # Top /now ribbon sits at the top of the homepage
    assert has_element?(view, ~s(#home-now-ribbon[href="/now"]))
    {ribbon_pos, _} = :binary.match(html, "id=\"home-now-ribbon\"")
    {bento_pos, _} = :binary.match(html, "id=\"home-bento\"")
    assert ribbon_pos < bento_pos

    # Hero interactive workspace tabs switch cleanly
    assert has_element?(view, "#hero-tab-now[aria-selected='true']")

    stack_html = view |> element("#hero-tab-stack") |> render_click()
    assert has_element?(view, "#hero-tab-stack[aria-selected='true']")
    assert stack_html =~ "Fault-tolerant backends"

    themes_html = view |> element("#hero-tab-themes") |> render_click()
    assert has_element?(view, "#hero-tab-themes[aria-selected='true']")
    assert themes_html =~ "Corgi Time"
    assert themes_html =~ "Aquarium"

    # Engineering principle bento switcher updates live
    principle_html = view |> element("#principle-btn-local-first") |> render_click()
    assert has_element?(view, "#principle-btn-local-first[aria-pressed='true']")
    assert principle_html =~ "Fast on-device state before the network"

    # Project showcase screenshot switcher toggles views live
    assert has_element?(view, ~s(#home-projects img[src="/images/etc-demo.webp"]))
    view |> element("#shot-switch-effortless-time-clock-1") |> render_click()
    assert has_element?(view, ~s(#home-projects img[src="/images/etc-home.webp"]))

    assert has_element?(view, ~s(#home-projects img[src="/images/rj-home.webp"]))
    view |> element("#shot-switch-restaurant-journal-1") |> render_click()
    assert has_element?(view, ~s(#home-projects img[src="/images/rj-log-visit.webp"]))

    # Recent posts topic filter updates live
    mobile_html = view |> element("#home-post-filter-mobile") |> render_click()
    assert has_element?(view, "#home-post-filter-mobile[aria-pressed='true']")
    assert mobile_html =~ "Restaurant Journal"

    infra_html = view |> element("#home-post-filter-infra") |> render_click()
    assert has_element?(view, "#home-post-filter-infra[aria-pressed='true']")
    assert infra_html =~ "RustDesk"
  end
end
