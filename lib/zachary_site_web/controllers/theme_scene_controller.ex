defmodule ZacharySiteWeb.ThemeSceneController do
  @moduledoc """
  Serves individual theme backdrop HTML fragments on demand so default themes
  pay zero SSR HTML/DOM cost for unused scenes.
  """
  use ZacharySiteWeb, :controller

  alias ZacharySite.Themes
  alias ZacharySiteWeb.ThemeScene

  def show(conn, %{"id" => raw_id}) do
    id = if raw_id == "brutalist-metal", do: "heavy-metal", else: raw_id

    if id in Themes.ids() do
      html = ThemeScene.render_scene_html(id)

      conn
      |> put_resp_content_type("text/html")
      |> put_resp_header("cache-control", "public, max-age=86400")
      |> send_resp(200, html)
    else
      conn
      |> put_resp_content_type("text/plain")
      |> send_resp(404, "Not Found")
    end
  end
end
