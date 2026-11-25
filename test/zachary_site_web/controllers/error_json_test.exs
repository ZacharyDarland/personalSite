defmodule ZacharySiteWeb.ErrorJSONTest do
  use ZacharySiteWeb.ConnCase, async: true

  test "renders 404" do
    assert ZacharySiteWeb.ErrorJSON.render("404.json", %{}) == %{errors: %{detail: "Not Found"}}
  end

  test "renders 500" do
    assert ZacharySiteWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
