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
        <p class="font-mono text-xs uppercase tracking-wider text-[#15803D]">
          Systems Engineer &amp; Solo Software Builder
        </p>
        <h1 class="text-3xl sm:text-4xl font-bold tracking-tight text-slate-900">
          Zachary Darland
        </h1>
        <p class="max-w-2xl text-base leading-relaxed text-slate-700">
          Running IT systems by day and shipping small software projects at night while finishing
          an M.S. in Computer Science.
        </p>
        <div class="flex flex-wrap items-center gap-3 pt-1">
          <.link
            navigate={~p"/blog"}
            class="rounded-md bg-[#15803D] px-4 py-2 text-sm font-medium text-white hover:bg-[#166534] transition-colors"
          >
            Blog &rarr;
          </.link>
          <.link
            navigate={~p"/projects"}
            class="rounded-md border border-slate-300 bg-white px-4 py-2 text-sm font-medium text-slate-800 hover:border-slate-400 transition-colors"
          >
            All Projects
          </.link>
        </div>
      </section>

      <section class="space-y-4">
        <div class="flex items-baseline justify-between border-b border-slate-200 pb-2">
          <h2 class="font-mono text-xs font-semibold uppercase tracking-wider text-slate-500">
            Active Projects
          </h2>
          <.link navigate={~p"/projects"} class="text-xs font-medium text-[#15803D] hover:underline">
            See ledger &rarr;
          </.link>
        </div>

        <div class="grid gap-4 sm:grid-cols-2">
          <.project_card :for={project <- @featured_projects} project={project} />
        </div>
      </section>

      <section class="space-y-4">
        <div class="flex items-baseline justify-between border-b border-slate-200 pb-2">
          <h2 class="font-mono text-xs font-semibold uppercase tracking-wider text-slate-500">
            Recent Field Notes
          </h2>
          <.link navigate={~p"/blog"} class="text-xs font-medium text-[#15803D] hover:underline">
            All posts &rarr;
          </.link>
        </div>

        <ul class="divide-y divide-slate-200">
          <li :for={post <- @recent_posts} class="py-3.5 first:pt-1 last:pb-1">
            <.link
              navigate={~p"/blog/#{post.id}"}
              class="group flex flex-col gap-1 sm:flex-row sm:items-baseline sm:justify-between"
            >
              <span class="font-medium text-slate-900 group-hover:text-[#15803D] transition-colors">
                {post.title}
              </span>
              <span class="font-mono text-xs text-slate-500 shrink-0">
                {Date.to_iso8601(post.date)} · {post.reading_time_min} min
              </span>
            </.link>
            <p class="mt-1 text-sm text-slate-600 line-clamp-2">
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
    <div class="rounded-lg border border-slate-200 bg-white/80 p-5">
      <.project_card_inner project={@project} linked={false} />
    </div>
    """
  end

  defp project_card(assigns) do
    ~H"""
    <.link
      navigate={@project.url}
      class="group rounded-lg border border-slate-200 bg-white/80 p-5 transition-colors hover:border-slate-400"
    >
      <.project_card_inner project={@project} linked={true} />
    </.link>
    """
  end

  attr :project, :map, required: true
  attr :linked, :boolean, required: true

  defp project_card_inner(assigns) do
    ~H"""
    <div class="flex items-center justify-between gap-2">
      <span class="font-mono text-xs text-slate-500">{@project.kind}</span>
      <span class={[
        "inline-flex items-center gap-1.5 rounded-full px-2 py-0.5 font-mono text-[11px] font-medium",
        @project.status == :live && "bg-emerald-50 text-[#15803D] border border-emerald-200",
        @project.status == :in_progress && "bg-amber-50 text-amber-800 border border-amber-200"
      ]}>
        <span class={[
          "size-1.5 rounded-full",
          @project.status == :live && "bg-[#15803D]",
          @project.status == :in_progress && "bg-amber-600"
        ]} />
        {@project.status_label}
      </span>
    </div>
    <h3 class={[
      "mt-2 text-base font-semibold text-slate-900",
      @linked && "group-hover:text-[#15803D] transition-colors"
    ]}>
      {@project.name}
    </h3>
    <p class="mt-1.5 text-sm leading-relaxed text-slate-600">
      {@project.summary}
    </p>
    """
  end
end
