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
       "Active software tools, 2-week Elixir/LiveView bets, and archived experiments by Zachary Darland."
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
        <h1 class="text-2xl sm:text-3xl font-bold tracking-tight text-slate-900">
          Projects
        </h1>
        <p class="text-sm sm:text-base text-slate-600 max-w-2xl">
          Apps and small utilities I am building or maintaining—from mobile tools to lightweight
          sysadmin helpers.
        </p>

        <div class="flex flex-wrap gap-2 pt-2">
          <button
            :for={{key, label} <- @filters}
            type="button"
            phx-click="filter"
            phx-value-status={key}
            class={[
              "cursor-pointer rounded-md px-3 py-1.5 font-mono text-xs transition-colors border",
              @active_filter == key && "bg-[#15803D] text-white border-[#15803D]",
              @active_filter != key &&
                "bg-white text-slate-700 border-slate-300 hover:border-slate-400"
            ]}
          >
            {label}
          </button>
        </div>
      </section>

      <section class="space-y-4">
        <div
          :if={@projects == []}
          class="rounded-lg border border-dashed border-slate-300 bg-white/60 p-8 text-center text-sm text-slate-500"
        >
          Nothing archived yet—every build starts small and gets evaluated at Day 30.
        </div>

        <article
          :for={project <- @projects}
          class="rounded-lg border border-slate-200 bg-white/80 p-5 space-y-2.5"
        >
          <div class="flex flex-wrap items-center justify-between gap-2">
            <div class="flex items-center gap-2.5">
              <h2 class="text-lg font-semibold text-slate-900">{project.name}</h2>
              <span class="font-mono text-xs text-slate-500">· {project.kind}</span>
            </div>
            <span class={[
              "rounded-full px-2.5 py-0.5 font-mono text-[11px] font-medium border",
              project.status == :live && "bg-emerald-50 text-[#15803D] border-emerald-200",
              project.status == :in_progress && "bg-amber-50 text-amber-800 border-amber-200",
              project.status == :archived && "bg-slate-100 text-slate-600 border-slate-300"
            ]}>
              {project.status_label}
            </span>
          </div>

          <p class="text-sm leading-relaxed text-slate-700">{project.summary}</p>

          <div class="flex flex-wrap items-center justify-between gap-3 pt-1">
            <div class="flex flex-wrap gap-1.5">
              <span
                :for={tech <- project.stack}
                class="rounded bg-slate-100 px-2 py-0.5 font-mono text-[11px] text-slate-700"
              >
                {tech}
              </span>
            </div>

            <.link
              :if={project.url}
              navigate={project.url}
              class="text-xs font-medium text-[#15803D] hover:underline font-mono"
            >
              Open &rarr;
            </.link>
          </div>
        </article>
      </section>
    </Layouts.app>
    """
  end
end
