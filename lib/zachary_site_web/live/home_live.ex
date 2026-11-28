defmodule ZacharySiteWeb.HomeLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySite.Projects

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, nil)
     |> assign(
       :meta_description,
       "Zachary Darland — systems engineer and solo software builder. Practical DevOps, security, K-12 IT notes, and small software projects."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/")
     |> assign(:featured_projects, Projects.featured_projects())
     |> assign(:recent_posts, Blog.recent_posts(5))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/">
      <section class="space-y-4">
        <p class="site-accent-text font-mono text-xs uppercase tracking-wider">
          Systems Engineer &amp; Solo Software Builder
        </p>
        <h1 class="site-heading text-3xl sm:text-4xl font-bold tracking-tight">
          Zachary Darland
        </h1>
        <p class="site-text max-w-2xl text-base leading-relaxed">
          Running IT systems by day and shipping small software projects at night while finishing
          an M.S. in Computer Science.
        </p>
        <div class="flex flex-wrap items-center gap-3 pt-1">
          <.link
            navigate={~p"/blog"}
            class="site-btn-primary px-4 py-2 text-sm font-medium"
          >
            Blog &rarr;
          </.link>
          <.link
            navigate={~p"/projects"}
            class="site-btn-secondary px-4 py-2 text-sm font-medium"
          >
            All Projects
          </.link>
        </div>
      </section>

      <section class="space-y-4">
        <div class="site-divider flex items-baseline justify-between border-b pb-2">
          <h2 class="site-subtle font-mono text-xs font-semibold uppercase tracking-wider">
            Active Projects
          </h2>
          <.link navigate={~p"/projects"} class="site-accent-text text-xs font-medium hover:underline">
            See ledger &rarr;
          </.link>
        </div>

        <div class="grid gap-4 sm:grid-cols-2">
          <.project_card :for={project <- @featured_projects} project={project} />
        </div>
      </section>

      <section class="space-y-4">
        <div class="site-divider flex items-baseline justify-between border-b pb-2">
          <h2 class="site-subtle font-mono text-xs font-semibold uppercase tracking-wider">
            Recent Field Notes
          </h2>
          <.link navigate={~p"/blog"} class="site-accent-text text-xs font-medium hover:underline">
            All posts &rarr;
          </.link>
        </div>

        <ul class="site-divider divide-y">
          <li :for={post <- @recent_posts} class="site-divider py-3.5 first:pt-1 last:pb-1">
            <.link
              navigate={~p"/blog/#{post.id}"}
              class="group flex flex-col gap-1 sm:flex-row sm:items-baseline sm:justify-between"
            >
              <span class="site-heading font-medium group-hover:underline underline-offset-4">
                {post.title}
              </span>
              <span class="site-subtle font-mono text-xs shrink-0">
                {Date.to_iso8601(post.date)} · {post.reading_time_min} min
              </span>
            </.link>
            <p class="site-muted mt-1 text-sm line-clamp-2">
              {post.description}
            </p>
          </li>
        </ul>
      </section>

      <.live_component module={ZacharySiteWeb.NewsletterBox} id="newsletter-home" source="home" />
    </Layouts.app>
    """
  end

  attr :project, :map, required: true

  defp project_card(%{project: %{url: nil}} = assigns) do
    ~H"""
    <div class="site-card p-5">
      <.project_card_inner project={@project} linked={false} />
    </div>
    """
  end

  defp project_card(%{project: %{external?: true}} = assigns) do
    ~H"""
    <.link
      href={@project.url}
      target="_blank"
      rel="noopener noreferrer"
      class="site-card-interactive group block p-5"
    >
      <.project_card_inner project={@project} linked={true} />
    </.link>
    """
  end

  defp project_card(assigns) do
    ~H"""
    <.link navigate={@project.url} class="site-card-interactive group block p-5">
      <.project_card_inner project={@project} linked={true} />
    </.link>
    """
  end

  attr :project, :map, required: true
  attr :linked, :boolean, required: true

  defp project_card_inner(assigns) do
    ~H"""
    <div class="flex items-center justify-between gap-2">
      <span class="site-subtle font-mono text-xs">{@project.kind}</span>
      <span class={[
        "inline-flex items-center gap-1.5 rounded-full px-2 py-0.5 font-mono text-[11px] font-medium",
        @project.status == :live && "site-badge-live",
        @project.status == :in_progress && "site-badge-progress"
      ]}>
        <span class="size-1.5 rounded-full bg-current" />
        {@project.status_label}
      </span>
    </div>
    <h3 class={[
      "site-heading mt-2 text-base font-semibold",
      @linked && "group-hover:underline underline-offset-4"
    ]}>
      {@project.name}
    </h3>
    <p class="site-muted mt-1.5 text-sm leading-relaxed">
      {@project.summary}
    </p>
    """
  end
end
