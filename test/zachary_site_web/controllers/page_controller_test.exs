defmodule ZacharySiteWeb.PageControllerTest do
  use ZacharySiteWeb.ConnCase

  test "GET /now", %{conn: conn} do
    conn = get(conn, ~p"/now")
    body = html_response(conn, 200)
    assert body =~ "What I am focused on right now"
    assert body =~ ~s(rel="canonical" href="https://zacharydarland.com/now")
  end
end
