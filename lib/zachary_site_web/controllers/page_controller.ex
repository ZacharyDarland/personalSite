defmodule ZacharySiteWeb.PageController do
  use ZacharySiteWeb, :controller

  def now(conn, _params) do
    conn
    |> assign(:page_title, "Now")
    |> assign(
      :meta_description,
      "What Zachary Darland is currently building, studying, and running."
    )
    |> assign(:canonical_url, "https://zacharydarland.com/now")
    |> render(:now)
  end
end
