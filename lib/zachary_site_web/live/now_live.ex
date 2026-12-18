defmodule ZacharySiteWeb.NowLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySite.Projects
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
    in_progress_projects = Projects.in_progress_projects()
    weekly_posts = Blog.posts_within_days(7)

    last_updated =
      ([List.first(Blog.all_posts()) && hd(Blog.all_posts()).date] ++
         Enum.map(in_progress_projects, & &1.updated_at))
      |> Enum.reject(&is_nil/1)
      |> Enum.max(Date, fn -> nil end)

    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("Now"))
     |> assign(
       :meta_description,
       "What Zachary Darland is currently building, studying, and running — in-progress projects and posts from the last week."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/now")
     |> assign(:in_progress_projects, in_progress_projects)
     |> assign(:weekly_posts, weekly_posts)
     |> assign(:last_updated, last_updated)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/now">
      <%!-- Top: Living /now focus section --%>
      <section id="now-focus-hero" class="hero-spotlight space-y-5">
        <div
          class="hero-ambient-orb -top-12 -left-16 size-64"
          aria-hidden="true"
        />

        <div class="relative z-10 space-y-4">
          <div class="flex flex-wrap items-center gap-3">
            <p
              id="now-last-updated"
              class="now-ribbon site-accent-text font-mono text-xs font-medium"
            >
              <span class="live-pulse-dot" aria-hidden="true" />
              <span>
                /now<%= if @last_updated do %>
                  · Updated
                  <time datetime={Date.to_iso8601(@last_updated)}>
                    {format_updated_date(@last_updated)}
                  </time>
                <% end %>
              </span>
            </p>
          </div>

          <h1 class="site-heading text-4xl sm:text-5xl font-semibold tracking-tight leading-[1.08]">
            What I am focused on right now
          </h1>

          <p class="site-text text-base sm:text-lg leading-relaxed max-w-2xl">
            Operating on a focused 10–15 hour/week nights-and-weekends build rhythm alongside client
            systems work and graduate coursework.
          </p>
        </div>
      </section>

      <section id="now-focus-grid" class="grid gap-4 lg:gap-5 xl:gap-6 md:grid-cols-2" data-reveal>
        <div class="bento-card p-6 flex flex-col justify-between space-y-4">
          <div class="space-y-2.5">
            <div class="inline-flex items-center gap-2">
              <.icon name="hero-server-stack-micro" class="size-4 site-accent-text" />
              <h2 class="site-heading text-lg font-semibold">
                Systems &amp; Study
              </h2>
            </div>
            <p class="site-text text-sm leading-relaxed">
              Managing school IT infrastructure and self-hosted Linux/Docker services while completing
              an <strong>M.S. in Computer Science at WGU</strong>.
            </p>
          </div>

          <div class="flex flex-wrap items-center gap-2 pt-1">
            <span class="site-tag px-2 py-0.5 font-mono text-[11px]">Linux &amp; Docker</span>
            <span class="site-tag px-2 py-0.5 font-mono text-[11px]">K-12 IT Ops</span>
            <span class="site-tag px-2 py-0.5 font-mono text-[11px]">M.S. CS @ WGU</span>
          </div>
        </div>

        <div class="bento-card bento-card-accent p-6 flex flex-col justify-between space-y-4">
          <div class="space-y-2.5">
            <div class="inline-flex items-center gap-2">
              <.icon name="hero-heart-micro" class="size-4 site-accent-text" />
              <h2 class="site-heading text-lg font-semibold">
                Outside the Terminal
              </h2>
            </div>
            <p class="site-text text-sm leading-relaxed">
              Chilling out with my wife and our corgis watching Nosotros Los Guapos
            </p>
          </div>

          <div class="flex flex-wrap items-center gap-2">
            <button
              type="button"
              data-theme-quick="corgi"
              class="site-pill cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 font-mono text-xs"
            >
              <.icon name="hero-sparkles-micro" class="size-3.5 site-accent-text" />
              <span>Summon Corgi Time theme</span>
            </button>
          </div>
        </div>
      </section>

      <section id="now-in-progress-projects" class="space-y-4" data-reveal>
        <div class="site-divider flex items-baseline justify-between border-b pb-2.5">
          <div class="space-y-1">
            <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
              On the Workbench
            </p>
            <h2 class="site-heading text-2xl font-semibold tracking-tight">
              In-Progress Projects
            </h2>
          </div>
          <.link
            navigate={~p"/projects"}
            class="site-accent-text font-mono text-xs font-medium hover:underline"
          >
            All projects &rarr;
          </.link>
        </div>

        <div
          :if={@in_progress_projects == []}
          class="site-card-dashed site-subtle p-8 text-center text-sm"
        >
          No projects are marked in progress right now.
          <.link navigate={~p"/projects"} class="site-accent-text ml-1 font-medium hover:underline">
            Browse all projects &rarr;
          </.link>
        </div>

        <div :if={@in_progress_projects != []} class="grid gap-4 lg:gap-5 sm:grid-cols-2">
          <.project_card :for={project <- @in_progress_projects} project={project} />
        </div>
      </section>

      <section id="now-weekly-posts" class="space-y-4" data-reveal>
        <div class="site-divider flex items-baseline justify-between border-b pb-2.5">
          <div class="space-y-1">
            <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
              Last 7 Days
            </p>
            <h2 class="site-heading text-2xl font-semibold tracking-tight">
              Recent Blog Posts
            </h2>
          </div>
          <.link
            navigate={~p"/blog"}
            class="site-accent-text font-mono text-xs font-medium hover:underline"
          >
            All posts &rarr;
          </.link>
        </div>

        <div
          :if={@weekly_posts == []}
          class="site-card-dashed site-subtle p-8 text-center text-sm"
        >
          No new posts published in the last 7 days.
          <.link navigate={~p"/blog"} class="site-accent-text ml-1 font-medium hover:underline">
            Browse earlier writeups &rarr;
          </.link>
        </div>

        <div :if={@weekly_posts != []} class="grid gap-4 lg:grid-cols-2">
          <.link
            :for={post <- @weekly_posts}
            navigate={~p"/blog/#{post.id}"}
            class="site-card-interactive group p-5 sm:p-6 flex flex-col justify-between gap-3 h-full"
          >
            <div class="space-y-1.5 min-w-0">
              <div class="site-subtle flex flex-wrap items-center gap-2 font-mono text-xs">
                <time datetime={Date.to_iso8601(post.date)}>{Date.to_iso8601(post.date)}</time>
                <span>·</span>
                <span>{post.reading_time_min} min read</span>
                <span
                  :for={tag <- Enum.take(post.tags, 3)}
                  class="site-tag px-1.5 py-0.5 text-[10px]"
                >
                  #{tag}
                </span>
              </div>
              <h3 class="site-heading text-lg font-semibold group-hover:site-accent-text group-hover:underline underline-offset-4 transition-colors">
                {post.title}
              </h3>
              <p class="site-muted text-sm line-clamp-2 leading-relaxed">
                {post.description}
              </p>
            </div>
            <span class="site-accent-text font-mono text-xs font-medium inline-flex items-center gap-1">
              Read article &rarr;
            </span>
          </.link>
        </div>
      </section>

      <.live_component module={ZacharySiteWeb.NewsletterBox} id="newsletter-now" source="now" />
    </Layouts.app>
    """
  end

  attr :project, :map, required: true

  defp project_card(assigns) do
    ~H"""
    <.link
      navigate={~p"/projects/#{@project.slug}"}
      class="site-card-interactive group flex flex-col justify-between p-5 sm:p-6"
    >
      <div>
        <div class="flex items-center justify-between gap-2">
          <span class="site-subtle font-mono text-xs">{@project.kind}</span>
          <span class={[
            "inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 font-mono text-[11px] font-medium",
            @project.status == :live && "site-badge-live",
            @project.status == :in_progress && "site-badge-progress"
          ]}>
            <span class="size-1.5 rounded-full bg-current" />
            {@project.status_label}
          </span>
        </div>
        <h3 class="site-heading mt-3 text-xl font-semibold group-hover:underline underline-offset-4">
          {@project.name}
        </h3>
        <p class="site-muted mt-1.5 text-sm leading-relaxed">
          {@project.summary}
        </p>
      </div>
      <div class="mt-4 flex flex-wrap items-center justify-between gap-2 pt-3 border-t site-divider">
        <div class="flex flex-wrap gap-1.5">
          <span
            :for={tech <- Enum.take(@project.stack, 3)}
            class="site-tag px-2 py-0.5 font-mono text-[10px]"
          >
            {tech}
          </span>
        </div>
        <span class="site-accent-text font-mono text-xs font-medium">
          View project &rarr;
        </span>
      </div>
    </.link>
    """
  end

  defp format_updated_date(%Date{} = date) do
    Calendar.strftime(date, "%B %-d, %Y")
  end
end
