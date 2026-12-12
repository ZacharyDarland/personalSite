defmodule ZacharySiteWeb.ProjectsLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Projects
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
    filters = [{"all", "All"} | Projects.available_statuses()]

    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("Projects"))
     |> assign(
       :meta_description,
       "Active software tools, mobile apps, and live utilities built by Zachary Darland."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/projects")
     |> assign(:filters, filters)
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
        <h1 class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight">
          Projects
        </h1>
        <p class="site-muted text-sm sm:text-base max-w-2xl">
          Software tools and apps I am actively building or running in production.
        </p>

        <div :if={length(@filters) > 2} class="flex flex-wrap gap-2 pt-2">
          <button
            :for={{key, label} <- @filters}
            type="button"
            phx-click="filter"
            phx-value-status={key}
            aria-pressed={@active_filter == key}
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

      <section class="space-y-5">
        <div
          :if={@projects == []}
          class="site-card-dashed site-subtle p-8 text-center text-sm"
        >
          No projects in this category yet.
        </div>

        <article
          :for={project <- @projects}
          class="site-card overflow-hidden"
        >
          <div class="p-5 sm:p-6 flex flex-col gap-5 sm:flex-row sm:items-start">
            <div class="flex-1 min-w-0 space-y-2.5">
              <div class="flex flex-wrap items-center justify-between gap-2">
                <div class="flex flex-wrap items-baseline gap-2">
                  <h2 class="site-heading text-xl font-semibold">
                    <.link
                      navigate={~p"/projects/#{project.slug}"}
                      class="hover:underline underline-offset-4"
                    >
                      {project.name}
                    </.link>
                  </h2>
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

                <div class="flex flex-wrap items-center gap-3 font-mono text-xs font-medium">
                  <.link
                    navigate={~p"/projects/#{project.slug}"}
                    class="site-accent-text hover:underline"
                  >
                    Details &rarr;
                  </.link>
                  <%= for link <- Enum.filter(project.links, & &1.primary?) do %>
                    <a
                      :if={link.external?}
                      href={link.url}
                      target="_blank"
                      rel="noopener noreferrer"
                      class="site-subtle hover:underline"
                    >
                      {link.label} &nearr;
                    </a>
                    <.link
                      :if={!link.external?}
                      navigate={link.url}
                      class="site-subtle hover:underline"
                    >
                      {link.label}
                    </.link>
                  <% end %>
                </div>
              </div>
            </div>

            <.link
              :if={shot = List.first(project.screenshots)}
              navigate={~p"/projects/#{project.slug}"}
              class="shrink-0 block overflow-hidden rounded-md border site-divider sm:w-44"
              aria-label={"View #{project.name} screenshots"}
            >
              <img
                src={shot.src}
                alt={shot.alt}
                width={shot.width}
                height={shot.height}
                loading="lazy"
                class={[
                  "w-full object-cover object-top transition-transform duration-200 hover:scale-[1.02]",
                  shot.orientation == :portrait && "h-44 sm:h-36",
                  shot.orientation != :portrait && "h-40 sm:h-28"
                ]}
              />
            </.link>
          </div>
        </article>
      </section>
    </Layouts.app>
    """
  end
end
