defmodule ZacharySiteWeb.NowLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySite.Projects

  @impl true
  def mount(_params, _session, socket) do
    recent_posts = Blog.recent_posts(2)

    last_updated =
      case recent_posts do
        [latest | _] -> latest.date
        [] -> nil
      end

    {:ok,
     socket
     |> assign(:page_title, "Now")
     |> assign(
       :meta_description,
       "What Zachary Darland is currently building, studying, and running."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/now")
     |> assign(:recent_projects, Projects.recently_touched(2))
     |> assign(:recent_posts, recent_posts)
     |> assign(:last_updated, last_updated)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/now">
      <section class="space-y-4">
        <p id="now-last-updated" class="site-accent-text font-mono text-xs uppercase tracking-wider">
          /now<%= if @last_updated do %>
            · Updated
            <time datetime={Date.to_iso8601(@last_updated)}>
              {format_updated_date(@last_updated)}
            </time>
          <% end %>
        </p>
        <h1 class="site-heading text-2xl sm:text-3xl font-bold tracking-tight">
          What I am focused on right now
        </h1>
        <p class="site-text text-sm sm:text-base leading-relaxed max-w-2xl">
          Operating on a focused 10–15 hour/week nights-and-weekends build rhythm alongside client
          systems work and graduate coursework.
        </p>
      </section>

      <section class="grid gap-4 sm:grid-cols-2">
        <div class="site-card p-5 space-y-3">
          <div class="flex items-baseline justify-between">
            <h2 class="site-subtle font-mono text-xs uppercase tracking-wider">
              Software &amp; Apps
            </h2>
            <.link navigate={~p"/projects"} class="site-accent-text font-mono text-xs hover:underline">
              All &rarr;
            </.link>
          </div>

          <ul class="space-y-3">
            <li :for={project <- @recent_projects} class="site-text text-sm leading-relaxed">
              <div class="flex flex-wrap items-baseline justify-between gap-2">
                <.link
                  :if={project.url && !project.external?}
                  navigate={project.url}
                  class="site-heading font-semibold hover:underline underline-offset-4"
                >
                  {project.name}
                </.link>
                <.link
                  :if={project.url && project.external?}
                  href={project.url}
                  target="_blank"
                  rel="noopener noreferrer"
                  class="site-heading font-semibold hover:underline underline-offset-4"
                >
                  {project.name}
                </.link>
                <strong :if={!project.url} class="site-heading">{project.name}</strong>
                <span class="site-subtle font-mono text-[11px]">{project.status_label}</span>
              </div>
              <p class="site-muted mt-0.5 text-xs">{project.summary}</p>
            </li>
          </ul>
        </div>

        <div class="site-card p-5 space-y-2">
          <h2 class="site-subtle font-mono text-xs uppercase tracking-wider">
            Systems &amp; Study
          </h2>
          <p class="site-text text-sm leading-relaxed">
            Managing school IT infrastructure and self-hosted Linux/Docker services while completing
            an <strong>M.S. in Computer Science at WGU</strong>.
          </p>
        </div>

        <div class="site-card p-5 space-y-3">
          <div class="flex items-baseline justify-between">
            <h2 class="site-subtle font-mono text-xs uppercase tracking-wider">
              Writing
            </h2>
            <.link navigate={~p"/blog"} class="site-accent-text font-mono text-xs hover:underline">
              All &rarr;
            </.link>
          </div>

          <ul class="space-y-3">
            <li :for={post <- @recent_posts} class="site-text text-sm leading-relaxed">
              <div class="flex flex-wrap items-baseline justify-between gap-2">
                <.link
                  navigate={~p"/blog/#{post.id}"}
                  class="site-heading font-semibold hover:underline underline-offset-4"
                >
                  {post.title}
                </.link>
                <time
                  datetime={Date.to_iso8601(post.date)}
                  class="site-subtle font-mono text-[11px]"
                >
                  {Date.to_iso8601(post.date)}
                </time>
              </div>
              <p class="site-muted mt-0.5 text-xs">{post.description}</p>
            </li>
          </ul>
        </div>

        <div class="site-card p-5 space-y-2">
          <h2 class="site-subtle font-mono text-xs uppercase tracking-wider">
            Outside the Terminal
          </h2>
          <p class="site-text text-sm leading-relaxed">
            Chilling out with my wife and our corgis watching Nosotros Los Guapos
          </p>
        </div>
      </section>
    </Layouts.app>
    """
  end

  defp format_updated_date(%Date{} = date) do
    Calendar.strftime(date, "%B %-d, %Y")
  end
end
