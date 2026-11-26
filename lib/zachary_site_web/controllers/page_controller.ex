defmodule ZacharySiteWeb.PageController do
  use ZacharySiteWeb, :controller

  alias ZacharySite.Blog
  alias ZacharySite.Projects

  def now(conn, _params) do
    conn
    |> assign(:page_title, "Now")
    |> assign(
      :meta_description,
      "What Zachary Darland is currently building, studying, and running."
    )
    |> assign(:canonical_url, "https://zacharydarland.com/now")
    |> assign(:recent_projects, Projects.recently_touched(2))
    |> assign(:recent_posts, Blog.recent_posts(2))
    |> render(:now)
  end
end
