defmodule ZacharySiteWeb.SitemapLive do
  @moduledoc """
  Human-readable HTML sitemap listing all pages, posts, tools, policies, and feeds.
  """
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog

  @impl true
  def mount(_params, _session, socket) do
    pages = [
      %{label: "Home", path: ~p"/"},
      %{label: "Now", path: ~p"/now"},
      %{label: "Writing", path: ~p"/blog"},
      %{label: "Projects", path: ~p"/projects"},
      %{label: "Tools", path: ~p"/tools"},
      %{label: "DNS & Email Hygiene Checker", path: ~p"/tools/dns-check"}
    ]

    feeds = [
      %{label: "RSS Feed", href: "/rss.xml"},
      %{label: "XML Sitemap", href: "/sitemap.xml"}
    ]

    {:ok,
     socket
     |> assign(:page_title, "Sitemap")
     |> assign(
       :meta_description,
       "All pages, posts, tools, and privacy policies on zacharydarland.com."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/sitemap")
     |> assign(:pages, pages)
     |> assign(:feeds, feeds)
     |> assign(:posts, Blog.all_posts())}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/sitemap">
      <div id="site-sitemap" class="space-y-8">
        <section class="site-divider space-y-2 border-b pb-6">
          <h1 class="site-heading text-2xl sm:text-3xl font-bold tracking-tight">
            Sitemap
          </h1>
          <p class="site-muted text-sm sm:text-base max-w-2xl">
            All pages, posts, tools, and policies on zacharydarland.com.
          </p>
        </section>

        <section class="space-y-3">
          <h2 class="site-subtle font-mono text-xs uppercase tracking-wider">
            Pages
          </h2>
          <ul class="space-y-2 text-sm">
            <li :for={page <- @pages} class="flex flex-wrap items-baseline justify-between gap-2">
              <.link
                navigate={page.path}
                class="site-heading font-medium hover:underline underline-offset-4"
              >
                {page.label}
              </.link>
              <span class="site-subtle font-mono text-xs">{page.path}</span>
            </li>
          </ul>
        </section>

        <section class="space-y-3">
          <h2 class="site-subtle font-mono text-xs uppercase tracking-wider">
            Writing
          </h2>
          <ul class="space-y-2 text-sm">
            <li :for={post <- @posts} class="flex flex-wrap items-baseline justify-between gap-2">
              <.link
                navigate={~p"/blog/#{post.id}"}
                class="site-heading font-medium hover:underline underline-offset-4"
              >
                {post.title}
              </.link>
              <time
                datetime={Date.to_iso8601(post.date)}
                class="site-subtle font-mono text-xs shrink-0"
              >
                {Date.to_iso8601(post.date)}
              </time>
            </li>
          </ul>
        </section>

        <section class="space-y-3">
          <h2 class="site-subtle font-mono text-xs uppercase tracking-wider">
            Privacy &amp; Legal
          </h2>
          <ul class="space-y-2 text-sm">
            <li class="flex flex-wrap items-baseline justify-between gap-2">
              <.link
                navigate={~p"/privacy/restaurant-journal"}
                class="site-heading font-medium hover:underline underline-offset-4"
              >
                Restaurant Journal Privacy Policy
              </.link>
              <span class="site-subtle font-mono text-xs">/privacy/restaurant-journal</span>
            </li>
          </ul>
        </section>

        <section class="space-y-3">
          <h2 class="site-subtle font-mono text-xs uppercase tracking-wider">
            Feeds
          </h2>
          <ul class="space-y-2 text-sm">
            <li :for={feed <- @feeds} class="flex flex-wrap items-baseline justify-between gap-2">
              <a
                href={feed.href}
                class="site-heading font-medium hover:underline underline-offset-4"
              >
                {feed.label}
              </a>
              <span class="site-subtle font-mono text-xs">{feed.href}</span>
            </li>
          </ul>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
