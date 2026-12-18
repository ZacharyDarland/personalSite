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
      <section class="hero-spotlight space-y-5">
        <div class="hero-ambient-orb -top-12 -left-16 size-64" aria-hidden="true" />
        <div class="relative z-10 space-y-3">
          <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
            Portfolio &amp; Tools
          </p>
          <h1 class="site-heading text-4xl sm:text-5xl font-semibold tracking-tight leading-[1.08]">
            Projects
          </h1>
          <p class="site-muted text-base max-w-2xl leading-relaxed">
            Software tools and apps I am actively building or running in production.
          </p>

          <div :if={length(@filters) > 2} class="flex flex-wrap items-center gap-2 pt-2">
            <button
              :for={{key, label} <- @filters}
              type="button"
              phx-click="filter"
              phx-value-status={key}
              aria-pressed={to_string(@active_filter == key)}
              class={[
                "cursor-pointer px-3.5 py-1.5 font-mono text-xs font-medium",
                @active_filter == key && "site-pill-active",
                @active_filter != key && "site-pill"
              ]}
            >
              {label}
            </button>
            <span class="site-subtle ml-1 font-mono text-xs">
              · {length(@projects)} shown
            </span>
          </div>
        </div>
      </section>

      <section class="space-y-6">
        <div
          :if={@projects == []}
          class="site-card-dashed site-subtle p-10 text-center text-sm"
        >
          No projects in this category yet.
        </div>

        <article
          :for={project <- @projects}
          class="bento-card overflow-hidden"
        >
          <div class="grid gap-6 xl:gap-8 p-6 sm:p-7 xl:p-8 lg:grid-cols-12 lg:items-center">
            <div class={[
              "space-y-4 min-w-0",
              project.screenshots != [] && "lg:col-span-7",
              project.screenshots == [] && "lg:col-span-12"
            ]}>
              <div class="flex flex-wrap items-center justify-between gap-2">
                <div class="flex flex-wrap items-baseline gap-2.5">
                  <h2 class="site-heading text-2xl font-semibold tracking-tight">
                    <.link
                      navigate={~p"/projects/#{project.slug}"}
                      class="hover:site-accent-text hover:underline underline-offset-4 transition-colors"
                    >
                      {project.name}
                    </.link>
                  </h2>
                  <span class="site-subtle font-mono text-xs">· {project.kind}</span>
                </div>
                <span class={[
                  "inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 font-mono text-[11px] font-medium",
                  project.status == :live && "site-badge-live",
                  project.status == :in_progress && "site-badge-progress",
                  project.status == :archived && "site-badge-archived"
                ]}>
                  <span class="size-1.5 rounded-full bg-current" />
                  {project.status_label}
                </span>
              </div>

              <p class="site-text text-sm sm:text-base leading-relaxed">{project.summary}</p>

              <p
                :if={first_highlight = List.first(project.highlights)}
                class="site-muted border-l-2 pl-3 text-xs leading-relaxed"
                style="border-color: var(--accent)"
              >
                {first_highlight}
              </p>

              <div class="flex flex-wrap gap-1.5">
                <span
                  :for={tech <- project.stack}
                  class="site-tag px-2.5 py-0.5 font-mono text-[11px]"
                >
                  {tech}
                </span>
              </div>

              <div class="site-divider border-t pt-4 flex flex-wrap items-center justify-between gap-3 font-mono text-xs font-medium">
                <div class="flex flex-wrap items-center gap-4">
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
                      class="site-subtle hover:site-heading hover:underline"
                    >
                      {link.label} &nearr;
                    </a>
                    <.link
                      :if={!link.external?}
                      navigate={link.url}
                      class="site-subtle hover:site-heading hover:underline"
                    >
                      {link.label} &rarr;
                    </.link>
                  <% end %>
                </div>

                <span class="site-subtle text-[11px]">
                  Updated {Date.to_iso8601(project.updated_at)}
                </span>
              </div>
            </div>

            <div
              :if={shot = List.first(project.screenshots)}
              class="lg:col-span-5 flex justify-center"
            >
              <div class="tilt-stage w-full flex justify-center">
                <.link
                  navigate={~p"/projects/#{project.slug}"}
                  data-tilt
                  data-tilt-max="3.5"
                  class="tilt-card block w-full"
                  aria-label={"View #{project.name} screenshots"}
                >
                  <%= if shot.orientation == :portrait do %>
                    <div class="device-frame-phone mx-auto max-w-[180px] xl:max-w-[220px]">
                      <div class="device-frame-phone-screen">
                        <img
                          src={shot.src}
                          alt={shot.alt}
                          width={shot.width}
                          height={shot.height}
                          loading="lazy"
                          class="w-full h-56 xl:h-68 object-cover object-top block"
                        />
                      </div>
                    </div>
                  <% else %>
                    <div class="device-frame-browser">
                      <div class="device-frame-bar">
                        <span class="device-frame-dot" />
                        <span class="device-frame-dot" />
                        <span class="device-frame-dot" />
                        <span class="site-subtle ml-1.5 font-mono text-[10px] truncate">
                          {project.slug}
                        </span>
                      </div>
                      <img
                        src={shot.src}
                        alt={shot.alt}
                        width={shot.width}
                        height={shot.height}
                        loading="lazy"
                        class="w-full h-48 lg:h-60 xl:h-72 object-cover object-top block"
                      />
                    </div>
                  <% end %>
                </.link>
              </div>
            </div>
          </div>
        </article>
      </section>
    </Layouts.app>
    """
  end
end
