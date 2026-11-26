defmodule ZacharySiteWeb.Plugs.Theme do
  @moduledoc """
  Reads the `zd_theme` cookie on browser requests and assigns `:theme` on `conn`
  so SSR HTML renders with zero theme flash.
  """
  import Plug.Conn

  alias ZacharySite.Themes

  def init(opts), do: opts

  def call(conn, _opts) do
    conn = fetch_cookies(conn)
    theme = Themes.valid_theme(conn.req_cookies["zd_theme"])
    assign(conn, :theme, theme)
  end
end
