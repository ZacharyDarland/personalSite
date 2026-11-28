defmodule ZacharySiteWeb.ProjectsLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Projects

  @filters [
    {"all", "All"},
    {"live", "Live"},
    {"in_progress", "In Progress"},
    {"archived", "Archived"}
  ]

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Projects")
     |> assign(
       :meta_description,
       "Active software tools, apps, and archived experiments by Zachary Darland."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/projects")
     |> assign(:filters, @filters)
     |> assign(:active_filter, "all")
     |> assign(:projects, Projects.all_projects())}
  end

  @impl true
  def handle_event("filter", %{"status" => status}, socket) do
    {:noreply,
     socket
     |> assign(:active_filter, status)
     |> assign(:projects, Projects.by_status(status))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/projects">
      <section class="space-y-3">
        <h1 class="site-heading text-2xl sm:text-3xl font-bold tracking-tight">
          Projects
        </h1>
        <p class="site-muted text-sm sm:text-base max-w-2xl">
          A variety of projects I'm either working on now or have worked on previously
        </p>

        <div class="flex flex-wrap gap-2 pt-2">
          <button
            :for={{key, label} <- @filters}
            type="button"
            phx-click="filter"
            phx-value-status={key}
            class={[
              "cursor-pointer px-3 py-1.5 font-mono text-xs transition-colors",
              @active_filter == key && "site-pill-active",
              @active_filter != key && "site-pill"
            ]}
          >
            {label}
          </button>
        </div>
      </section>

      <section class="space-y-4">
        <div
          :if={@projects == []}
          class="site-card-dashed site-subtle p-8 text-center text-sm"
        >
          Nothing archived yet—every build starts small and gets evaluated at Day 30.
        </div>

        <article
          :for={project <- @projects}
          class="site-card p-5 space-y-2.5"
        >
          <div class="flex flex-wrap items-center justify-between gap-2">
            <div class="flex items-center gap-2.5">
              <h2 class="site-heading text-lg font-semibold">{project.name}</h2>
              <span class="site-subtle font-mono text-xs">· {project.kind}</span>
            </div>
            <span class={[
              "rounded-full px-2.5 py-0.5 font-mono text-[11px] font-medium",
              project.status == :live && "site-badge-live",
              project.status == :in_progress && "site-badge-progress",
              project.status == :archived && "site-badge-archived"
            ]}>
              {project.status_label}
            </span>
          </div>

          <p class="site-text text-sm leading-relaxed">{project.summary}</p>

          <div class="flex flex-wrap items-center justify-between gap-3 pt-1">
            <div class="flex flex-wrap gap-1.5">
              <span
                :for={tech <- project.stack}
                class="site-tag px-2 py-0.5 font-mono text-[11px]"
              >
                {tech}
              </span>
            </div>

            <.link
              :if={project.url && !project.external?}
              navigate={project.url}
              class="site-accent-text text-xs font-medium hover:underline font-mono"
            >
              Open &rarr;
            </.link>
            <.link
              :if={project.url && project.external?}
              href={project.url}
              target="_blank"
              rel="noopener noreferrer"
              class="site-accent-text text-xs font-medium hover:underline font-mono"
            >
              Visit &rarr;
            </.link>
          </div>
        </article>
      </section>
    </Layouts.app>
    """
  end
end
