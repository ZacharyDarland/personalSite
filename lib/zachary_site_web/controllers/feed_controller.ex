defmodule ZacharySiteWeb.FeedController do
  @moduledoc """
  Machine-readable sitemap and health check endpoints (/sitemap.xml, /healthz).
  """
  use ZacharySiteWeb, :controller

  alias ZacharySite.Blog
  alias ZacharySite.Projects

  @base_url "https://zacharydarland.com"

  def sitemap(conn, _params) do
    static_entries =
      [
        "/",
        "/projects",
        "/blog",
        "/tools",
        "/tools/dns-check",
        "/now",
        "/contact",
        "/sitemap",
        "/privacy/restaurant-journal"
      ]
      |> Enum.map(&"  <url><loc>#{@base_url}#{&1}</loc></url>")

    project_entries =
      Projects.all_projects()
      |> Enum.map(fn project ->
        "  <url><loc>#{@base_url}/projects/#{project.slug}</loc><lastmod>#{Date.to_iso8601(project.updated_at)}</lastmod></url>"
      end)

    post_entries =
      Blog.all_posts()
      |> Enum.map(fn post ->
        "  <url><loc>#{@base_url}/blog/#{post.id}</loc><lastmod>#{Date.to_iso8601(post.date)}</lastmod></url>"
      end)

    url_entries = Enum.join(static_entries ++ project_entries ++ post_entries, "\n")

    xml = """
    <?xml version="1.0" encoding="UTF-8"?>
    <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
    #{url_entries}
    </urlset>
    """

    conn
    |> put_resp_content_type("application/xml")
    |> send_resp(200, xml)
  end

  def healthz(conn, _params) do
    conn
    |> put_resp_content_type("text/plain")
    |> send_resp(200, "ok\n")
  end
end
