defmodule ZacharySiteWeb.FeedController do
  @moduledoc """
  Machine-readable feeds and health check (/rss.xml, /sitemap.xml, /healthz).
  """
  use ZacharySiteWeb, :controller

  alias ZacharySite.Blog

  @base_url "https://zacharydarland.com"

  def rss(conn, _params) do
    posts = Blog.all_posts()

    items_xml =
      Enum.map_join(posts, "\n", fn post ->
        url = "#{@base_url}/blog/#{post.id}"
        pub_date = format_rfc1123(post.date)

        """
            <item>
              <title>#{escape_xml(post.title)}</title>
              <link>#{url}</link>
              <guid isPermaLink="true">#{url}</guid>
              <pubDate>#{pub_date}</pubDate>
              <description>#{escape_xml(post.description)}</description>
            </item>
        """
      end)

    xml = """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
      <channel>
        <title>Zachary Darland — Field Notes</title>
        <link>#{@base_url}</link>
        <description>DevOps, security, K-12 IT operations, and Elixir/LiveView build logs.</description>
        <language>en-us</language>
        <atom:link href="#{@base_url}/rss.xml" rel="self" type="application/rss+xml" />
    #{items_xml}
      </channel>
    </rss>
    """

    conn
    |> put_resp_content_type("application/rss+xml")
    |> send_resp(200, xml)
  end

  def sitemap(conn, _params) do
    static_urls = [
      "/",
      "/projects",
      "/blog",
      "/tools",
      "/tools/dns-check",
      "/now",
      "/sitemap",
      "/privacy/restaurant-journal"
    ]

    post_urls = Enum.map(Blog.all_posts(), &"/blog/#{&1.id}")

    url_entries =
      Enum.map_join(static_urls ++ post_urls, "\n", fn path ->
        "  <url><loc>#{@base_url}#{path}</loc></url>"
      end)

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

  defp format_rfc1123(date) do
    {:ok, dt} = DateTime.new(date, ~T[12:00:00], "Etc/UTC")
    Calendar.strftime(dt, "%a, %d %b %Y %H:%M:%S GMT")
  end

  defp escape_xml(str) do
    str
    |> to_string()
    |> String.replace("&", "&amp;")
    |> String.replace("<", "&lt;")
    |> String.replace(">", "&gt;")
    |> String.replace("\"", "&quot;")
    |> String.replace("'", "&apos;")
  end
end
