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
      <article class="space-y-8">
        <header class="site-divider space-y-4 border-b pb-6">
          <.link
            navigate={~p"/projects"}
            class="site-subtle inline-block font-mono text-xs hover:underline underline-offset-4"
          >
            &larr; All Projects
          </.link>

          <div class="flex flex-wrap items-center gap-3">
            <h1 class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight">
              {@project.name}
            </h1>
            <span class={[
              "inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 font-mono text-[11px] font-medium",
              @project.status == :live && "site-badge-live",
              @project.status == :in_progress && "site-badge-progress",
              @project.status == :archived && "site-badge-archived"
            ]}>
              <span class="size-1.5 rounded-full bg-current" />
              {@project.status_label}
            </span>
          </div>

          <p class="site-text text-base leading-relaxed max-w-2xl">
            {@project.summary}
          </p>

          <div class="flex flex-wrap items-center gap-3 pt-1">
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

          <div class="flex flex-wrap items-center gap-2 pt-1">
            <span class="site-subtle font-mono text-xs">{@project.kind}</span>
            <span class="site-subtle font-mono text-xs">·</span>
            <span class="site-subtle font-mono text-xs">
              Updated {Date.to_iso8601(@project.updated_at)}
            </span>
          </div>
        </header>

        <section :if={@project.screenshots != []} class="space-y-4">
          <h2 class="site-heading text-xl font-semibold tracking-tight">Screenshots</h2>
          <div class={[
            "grid gap-5",
            portrait_gallery?(@project.screenshots) && "sm:grid-cols-2",
            !portrait_gallery?(@project.screenshots) && "grid-cols-1"
          ]}>
            <figure
              :for={shot <- @project.screenshots}
              class="site-card overflow-hidden p-3 space-y-2.5"
            >
              <div class={[
                "overflow-hidden rounded border site-divider",
                shot.orientation == :portrait && "mx-auto max-w-[290px]"
              ]}>
                <img
                  src={shot.src}
                  alt={shot.alt}
                  width={shot.width}
                  height={shot.height}
                  loading="lazy"
                  class="w-full h-auto block"
                />
              </div>
              <figcaption class="site-subtle text-xs leading-relaxed px-1">
                {shot.caption}
              </figcaption>
            </figure>
          </div>
        </section>

        <section class="space-y-4">
          <h2 class="site-heading text-xl font-semibold tracking-tight">Overview</h2>
          <div class="space-y-3 max-w-2xl">
            <p
              :for={paragraph <- @project.overview}
              class="site-text text-sm sm:text-base leading-relaxed"
            >
              {paragraph}
            </p>
          </div>
        </section>

        <section :if={@project.highlights != []} class="space-y-3">
          <h2 class="site-heading text-xl font-semibold tracking-tight">Under the Hood</h2>
          <ul class="site-card p-5 space-y-2.5 list-disc pl-9">
            <li :for={item <- @project.highlights} class="site-text text-sm leading-relaxed">
              {item}
            </li>
          </ul>
        </section>

        <section class="space-y-3">
          <h2 class="site-heading text-xl font-semibold tracking-tight">Stack</h2>
          <div class="flex flex-wrap gap-2">
            <span
              :for={tech <- @project.stack}
              class="site-tag px-2.5 py-1 font-mono text-xs"
            >
              {tech}
            </span>
          </div>
        </section>

        <section :if={@related_posts != []} class="space-y-4">
          <div class="site-divider flex items-baseline justify-between border-b pb-2">
            <h2 class="site-heading text-xl font-semibold tracking-tight">Related Posts</h2>
            <.link navigate={~p"/blog"} class="site-accent-text text-xs font-medium hover:underline">
              All posts &rarr;
            </.link>
          </div>

          <ul class="site-divider divide-y">
            <li :for={post <- @related_posts} class="site-divider py-3.5 first:pt-1 last:pb-1">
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
              <p class="site-muted mt-1 text-sm">{post.description}</p>
            </li>
          </ul>
        </section>
      </article>
    </Layouts.app>
    """
  end

  defp portrait_gallery?(shots) do
    Enum.all?(shots, &(&1.orientation == :portrait))
  end
end
