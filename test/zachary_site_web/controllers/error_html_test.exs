defmodule ZacharySiteWeb.ErrorHTMLTest do
  use ZacharySiteWeb.ConnCase, async: true

  import Phoenix.Template, only: [render_to_string: 4]

  test "renders themed 404.html with navigation links" do
    html = render_to_string(ZacharySiteWeb.ErrorHTML, "404", "html", [])
    assert html =~ "404 · Not Found"
    assert html =~ "That page doesn't exist."
    assert html =~ ~s(href="/")
    assert html =~ ~s(href="/blog")
    assert html =~ ~s(href="/sitemap")
  end

  test "renders themed 500.html with navigation links" do
    html = render_to_string(ZacharySiteWeb.ErrorHTML, "500", "html", [])
    assert html =~ "500 · Server Error"
    assert html =~ "Something went wrong on this end."
    assert html =~ ~s(href="/")
    assert html =~ ~s(href="/contact")
  end
end
