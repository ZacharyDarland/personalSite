defmodule ZacharySiteWeb.ProjectsLive.Show do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySite.Projects
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(%{"slug" => slug}, _session, socket) do
    project = Projects.get_project_by_slug!(slug)
    related_posts = Blog.posts_by_ids(project.post_ids)

    {:ok,
     socket
     |> assign(:project, project)
     |> assign(:related_posts, related_posts)
     |> assign(:page_title, SEO.page_title(project.name))
     |> assign(:meta_description, project.summary)
     |> assign(:canonical_url, "https://zacharydarland.com/projects/#{project.slug}")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path={"/projects/#{@project.slug}"}>
      <article class="space-y-10">
        <header class="bento-card p-6 sm:p-8 space-y-5">
          <div
            class="bento-grid-pattern bento-mask-radial pointer-events-none absolute inset-0 opacity-50"
            aria-hidden="true"
          />
          <div class="relative z-10 space-y-4">
            <.link
              navigate={~p"/projects"}
              class="site-subtle hover:site-accent-text inline-block font-mono text-xs hover:underline underline-offset-4 transition-colors"
            >
              &larr; All Projects
            </.link>

            <div class="flex flex-wrap items-center gap-3">
              <h1 class="site-heading text-3xl sm:text-5xl font-semibold tracking-tight leading-[1.08]">
                {@project.name}
              </h1>
              <span class={[
                "inline-flex items-center gap-1.5 rounded-full px-3 py-1 font-mono text-xs font-medium",
                @project.status == :live && "site-badge-live",
                @project.status == :in_progress && "site-badge-progress",
                @project.status == :archived && "site-badge-archived"
              ]}>
                <span class="size-1.5 rounded-full bg-current" />
                {@project.status_label}
              </span>
            </div>

            <p class="site-text text-base sm:text-lg leading-relaxed max-w-3xl">
              {@project.summary}
            </p>

            <div class="flex flex-wrap items-center justify-between gap-4 pt-2">
              <div class="flex flex-wrap items-center gap-3">
                <%= for link <- @project.links do %>
                  <a
                    :if={link.external?}
                    href={link.url}
                    target="_blank"
                    rel="noopener noreferrer"
                    class={[
                      "px-4 py-2 text-sm font-medium",
                      link.primary? && "site-btn-primary",
                      !link.primary? && "site-btn-secondary"
                    ]}
                  >
                    {link.label} &nearr;
                  </a>
                  <.link
                    :if={!link.external?}
                    navigate={link.url}
                    class={[
                      "px-4 py-2 text-sm font-medium",
                      link.primary? && "site-btn-primary",
                      !link.primary? && "site-btn-secondary"
                    ]}
                  >
                    {link.label} &rarr;
                  </.link>
                <% end %>
              </div>

              <div class="flex flex-wrap items-center gap-2 font-mono text-xs site-subtle">
                <span>{@project.kind}</span>
                <span>·</span>
                <span>Updated {Date.to_iso8601(@project.updated_at)}</span>
              </div>
            </div>
          </div>
        </header>

        <section :if={@project.screenshots != []} class="space-y-4" data-reveal>
          <div class="flex items-baseline justify-between gap-2">
            <h2 class="site-heading text-2xl font-semibold tracking-tight">Screenshots</h2>
            <span class="site-subtle font-mono text-xs">Click any frame to zoom</span>
          </div>

          <div class={[
            "grid gap-5",
            portrait_gallery?(@project.screenshots) && "sm:grid-cols-2",
            !portrait_gallery?(@project.screenshots) && "lg:grid-cols-2"
          ]}>
            <figure
              :for={shot <- @project.screenshots}
              class="bento-card overflow-hidden p-4 space-y-3 flex flex-col justify-between"
            >
              <button
                type="button"
                data-lightbox-src={shot.src}
                data-lightbox-alt={shot.alt}
                data-lightbox-caption={shot.caption}
                class="group cursor-zoom-in block w-full text-left"
              >
                <%= if shot.orientation == :portrait do %>
                  <div class="device-frame-phone mx-auto max-w-[270px] xl:max-w-[310px] transition-transform duration-200 group-hover:scale-[1.015]">
                    <div class="device-frame-phone-screen">
                      <img
                        src={shot.src}
                        alt={shot.alt}
                        width={shot.width}
                        height={shot.height}
                        loading="lazy"
                        class="w-full h-auto block"
                      />
                    </div>
                  </div>
                <% else %>
                  <div class="device-frame-browser transition-transform duration-200 group-hover:scale-[1.01]">
                    <div class="device-frame-bar">
                      <span class="device-frame-dot" />
                      <span class="device-frame-dot" />
                      <span class="device-frame-dot" />
                    </div>
                    <img
                      src={shot.src}
                      alt={shot.alt}
                      width={shot.width}
                      height={shot.height}
                      loading="lazy"
                      class="w-full h-auto block"
                    />
                  </div>
                <% end %>
              </button>
              <figcaption class="site-subtle text-xs leading-relaxed px-1">
                {shot.caption}
              </figcaption>
            </figure>
          </div>
        </section>

        <div class="grid gap-8 lg:grid-cols-12" data-reveal>
          <div class="lg:col-span-8 space-y-8">
            <section class="space-y-4">
              <h2 class="site-heading text-2xl font-semibold tracking-tight">Overview</h2>
              <div class="space-y-4">
                <p
                  :for={paragraph <- @project.overview}
                  class="site-text text-sm sm:text-base leading-relaxed"
                >
                  {paragraph}
                </p>
              </div>
            </section>

            <section :if={@project.highlights != []} class="space-y-4">
              <h2 class="site-heading text-2xl font-semibold tracking-tight">Under the Hood</h2>
              <ul class="space-y-3">
                <li
                  :for={item <- @project.highlights}
                  class="site-card p-4 flex items-start gap-3 text-sm leading-relaxed site-text"
                >
                  <.icon
                    name="hero-check-circle-micro"
                    class="size-4 site-accent-text shrink-0 mt-0.5"
                  />
                  <span>{item}</span>
                </li>
              </ul>
            </section>
          </div>

          <aside class="lg:col-span-4 space-y-4">
            <div class="bento-card p-5 space-y-4 lg:sticky lg:top-24">
              <h2 class="site-heading text-lg font-semibold">Stack &amp; Metadata</h2>

              <div class="flex flex-wrap gap-2">
                <span
                  :for={tech <- @project.stack}
                  class="site-tag px-2.5 py-1 font-mono text-xs"
                >
                  {tech}
                </span>
              </div>

              <dl class="site-divider border-t pt-4 space-y-2.5 text-xs">
                <div class="flex items-center justify-between gap-2">
                  <dt class="site-subtle font-mono">Type</dt>
                  <dd class="site-heading font-medium">{@project.kind}</dd>
                </div>
                <div class="flex items-center justify-between gap-2">
                  <dt class="site-subtle font-mono">Status</dt>
                  <dd class="site-heading font-medium">{@project.status_label}</dd>
                </div>
                <div class="flex items-center justify-between gap-2">
                  <dt class="site-subtle font-mono">Updated</dt>
                  <dd class="site-heading font-mono">{Date.to_iso8601(@project.updated_at)}</dd>
                </div>
              </dl>
            </div>
          </aside>
        </div>

        <section :if={@related_posts != []} class="space-y-4" data-reveal>
          <div class="site-divider flex items-baseline justify-between border-b pb-2.5">
            <h2 class="site-heading text-2xl font-semibold tracking-tight">Related Posts</h2>
            <.link
              navigate={~p"/blog"}
              class="site-accent-text font-mono text-xs font-medium hover:underline"
            >
              All posts &rarr;
            </.link>
          </div>

          <div class="grid gap-3">
            <.link
              :for={post <- @related_posts}
              navigate={~p"/blog/#{post.id}"}
              class="site-card-interactive group p-5 flex flex-col gap-1.5 sm:flex-row sm:items-center sm:justify-between"
            >
              <div class="space-y-1 min-w-0">
                <p class="site-heading font-semibold group-hover:site-accent-text group-hover:underline underline-offset-4 transition-colors">
                  {post.title}
                </p>
                <p class="site-muted text-sm">{post.description}</p>
              </div>
              <span class="site-subtle font-mono text-xs shrink-0">
                {Date.to_iso8601(post.date)} · {post.reading_time_min} min
              </span>
            </.link>
          </div>
        </section>
      </article>

      <%!-- Screenshot Lightbox Modal --%>
      <div
        id="project-lightbox"
        class="lightbox-backdrop"
        role="dialog"
        aria-modal="true"
        aria-label="Expanded screenshot"
        hidden
      >
        <div class="bento-card max-w-6xl w-full max-h-[90vh] flex flex-col overflow-hidden p-4 space-y-3">
          <div class="flex items-center justify-between gap-3">
            <p data-lightbox-caption class="site-muted text-xs truncate"></p>
            <button
              type="button"
              data-lightbox-close
              aria-label="Close screenshot preview"
              class="site-pill cursor-pointer px-2.5 py-1 font-mono text-xs shrink-0"
            >
              Close (ESC)
            </button>
          </div>
          <div class="overflow-auto flex justify-center">
            <img
              data-lightbox-img
              src=""
              alt=""
              class="max-h-[75vh] w-auto object-contain rounded"
            />
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  defp portrait_gallery?(shots) do
    Enum.all?(shots, &(&1.orientation == :portrait))
  end
end
