defmodule ZacharySiteWeb.NowLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySite.Projects

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Now")
     |> assign(
       :meta_description,
       "What Zachary Darland is currently building, studying, and running."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/now")
     |> assign(:recent_projects, Projects.recently_touched(2))
     |> assign(:recent_posts, Blog.recent_posts(2))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/now">
      <section class="space-y-4">
        <p class="font-mono text-xs uppercase tracking-wider text-[#15803D]">
          /now · Updated November 2026
        </p>
        <h1 class="text-2xl sm:text-3xl font-bold tracking-tight text-slate-900">
          What I am focused on right now
        </h1>
        <p class="text-sm sm:text-base leading-relaxed text-slate-700 max-w-2xl">
          Operating on a focused 10–15 hour/week nights-and-weekends build rhythm alongside client
          systems work and graduate coursework.
        </p>
      </section>

      <section class="grid gap-4 sm:grid-cols-2">
        <div class="rounded-lg border border-slate-200 bg-white/80 p-5 space-y-3">
          <div class="flex items-baseline justify-between">
            <h2 class="font-mono text-xs uppercase tracking-wider text-slate-500">
              Software &amp; Apps
            </h2>
            <.link navigate={~p"/projects"} class="font-mono text-xs text-[#15803D] hover:underline">
              All &rarr;
            </.link>
          </div>

          <ul class="space-y-3">
            <li :for={project <- @recent_projects} class="text-sm leading-relaxed text-slate-700">
              <div class="flex flex-wrap items-baseline justify-between gap-2">
                <.link
                  :if={project.url}
                  navigate={project.url}
                  class="font-semibold text-slate-900 hover:text-[#15803D] underline underline-offset-4"
                >
                  {project.name}
                </.link>
                <strong :if={!project.url} class="text-slate-900">{project.name}</strong>
                <span class="font-mono text-[11px] text-slate-500">{project.status_label}</span>
              </div>
              <p class="mt-0.5 text-xs text-slate-600">{project.summary}</p>
            </li>
          </ul>
        </div>

        <div class="rounded-lg border border-slate-200 bg-white/80 p-5 space-y-2">
          <h2 class="font-mono text-xs uppercase tracking-wider text-slate-500">
            Systems &amp; Study
          </h2>
          <p class="text-sm leading-relaxed text-slate-700">
            Managing school IT infrastructure and self-hosted Linux/Docker services while completing
            an <strong>M.S. in Computer Science at WGU</strong>.
          </p>
        </div>

        <div class="rounded-lg border border-slate-200 bg-white/80 p-5 space-y-3">
          <div class="flex items-baseline justify-between">
            <h2 class="font-mono text-xs uppercase tracking-wider text-slate-500">
              Writing
            </h2>
            <.link navigate={~p"/blog"} class="font-mono text-xs text-[#15803D] hover:underline">
              All &rarr;
            </.link>
          </div>

          <ul class="space-y-3">
            <li :for={post <- @recent_posts} class="text-sm leading-relaxed text-slate-700">
              <div class="flex flex-wrap items-baseline justify-between gap-2">
                <.link
                  navigate={~p"/blog/#{post.id}"}
                  class="font-semibold text-slate-900 hover:text-[#15803D] underline underline-offset-4"
                >
                  {post.title}
                </.link>
                <time
                  datetime={Date.to_iso8601(post.date)}
                  class="font-mono text-[11px] text-slate-500"
                >
                  {Date.to_iso8601(post.date)}
                </time>
              </div>
              <p class="mt-0.5 text-xs text-slate-600">{post.description}</p>
            </li>
          </ul>
        </div>

        <div class="rounded-lg border border-slate-200 bg-white/80 p-5 space-y-2">
          <h2 class="font-mono text-xs uppercase tracking-wider text-slate-500">
            Outside the Terminal
          </h2>
          <p class="text-sm leading-relaxed text-slate-700">
            Chilling out with my wife and our corgis watching Nosotros Los Guapos
          </p>
        </div>
      </section>
    </Layouts.app>
    """
  end
end
