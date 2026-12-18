defmodule ZacharySiteWeb.SitemapLive do
  @moduledoc """
  Human-readable HTML sitemap listing all pages, projects, posts, tools, and policies.
  """
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySite.Projects
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
    pages = [
      %{label: "Home", path: ~p"/"},
      %{label: "Now", path: ~p"/now"},
      %{label: "Blog", path: ~p"/blog"},
      %{label: "Projects", path: ~p"/projects"},
      %{label: "Tools", path: ~p"/tools"},
      %{label: "DNS & Email Hygiene Checker", path: ~p"/tools/dns-check"},
      %{label: "Contact & Consulting", path: ~p"/contact"}
    ]

    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("Sitemap"))
     |> assign(
       :meta_description,
       "All pages, projects, posts, tools, and privacy policies on zacharydarland.com."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/sitemap")
     |> assign(:pages, pages)
     |> assign(:projects, Projects.all_projects())
     |> assign(:posts, Blog.all_posts())}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/sitemap">
      <div id="site-sitemap" class="space-y-10">
        <section class="space-y-3">
          <h1 class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight">
            Sitemap
          </h1>
          <p class="site-muted text-sm sm:text-base max-w-2xl">
            All pages, projects, posts, tools, and policies on zacharydarland.com.
          </p>
        </section>

        <div class="grid gap-6 lg:grid-cols-2 lg:items-start">
          <section class="space-y-3 min-w-0">
            <h2 class="site-heading text-lg font-semibold">Pages</h2>
            <ul class="site-card site-divider divide-y px-5">
              <li
                :for={page <- @pages}
                class="site-divider py-3 flex items-baseline justify-between gap-4"
              >
                <.link
                  navigate={page.path}
                  class="site-heading text-sm font-medium hover:underline underline-offset-4"
                >
                  {page.label}
                </.link>
                <span class="site-subtle font-mono text-xs shrink-0">{page.path}</span>
              </li>
            </ul>
          </section>

          <section class="space-y-3 min-w-0">
            <h2 class="site-heading text-lg font-semibold">Projects</h2>
            <ul class="site-card site-divider divide-y px-5">
              <li
                :for={project <- @projects}
                class="site-divider py-3 flex items-baseline justify-between gap-4"
              >
                <.link
                  navigate={~p"/projects/#{project.slug}"}
                  class="site-heading text-sm font-medium hover:underline underline-offset-4"
                >
                  {project.name}
                </.link>
                <span class="site-subtle font-mono text-xs shrink-0">
                  /projects/{project.slug}
                </span>
              </li>
            </ul>
          </section>

          <section class="space-y-3 lg:col-span-2 min-w-0">
            <h2 class="site-heading text-lg font-semibold">Blog</h2>
            <ul class="site-card site-divider divide-y px-5">
              <li
                :for={post <- @posts}
                class="site-divider py-3 flex flex-col gap-1 sm:flex-row sm:items-baseline sm:justify-between"
              >
                <.link
                  navigate={~p"/blog/#{post.id}"}
                  class="site-heading text-sm font-medium hover:underline underline-offset-4"
                >
                  {post.title}
                </.link>
                <span class="site-subtle font-mono text-xs shrink-0">
                  {Date.to_iso8601(post.date)}
                </span>
              </li>
            </ul>
          </section>

          <section class="space-y-3 min-w-0">
            <h2 class="site-heading text-lg font-semibold">Legal &amp; Privacy</h2>
            <ul class="site-card site-divider divide-y px-5">
              <li class="site-divider py-3 flex items-baseline justify-between gap-4">
                <.link
                  navigate={~p"/privacy/restaurant-journal"}
                  class="site-heading text-sm font-medium hover:underline underline-offset-4"
                >
                  Restaurant Journal Privacy Policy
                </.link>
                <span class="site-subtle font-mono text-xs shrink-0">
                  /privacy/restaurant-journal
                </span>
              </li>
            </ul>
          </section>

          <section class="space-y-3 min-w-0">
            <h2 class="site-heading text-lg font-semibold">Machine-Readable</h2>
            <ul class="site-card site-divider divide-y px-5">
              <li class="site-divider py-3 flex items-baseline justify-between gap-4">
                <a
                  href="/sitemap.xml"
                  class="site-heading text-sm font-medium hover:underline underline-offset-4"
                >
                  XML Sitemap
                </a>
                <span class="site-subtle font-mono text-xs shrink-0">/sitemap.xml</span>
              </li>
            </ul>
          </section>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
