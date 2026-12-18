defmodule ZacharySiteWeb.WritingLive.Index do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
    all_posts = Blog.all_posts()

    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("Blog"))
     |> assign(
       :meta_description,
       "Technical writeups, self-hosting checklists, and build logs from Zachary Darland."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/blog")
     |> assign(:active_tag, "all")
     |> assign(:query, "")
     |> assign(:suggested_tags, [])
     |> assign(:total_count, length(all_posts))
     |> assign(:posts, all_posts)}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    tag = Map.get(params, "tag", "all")
    query = Map.get(params, "q", "")

    {:noreply,
     socket
     |> assign(:active_tag, tag)
     |> assign(:query, query)
     |> assign(:suggested_tags, Blog.suggest_tags(query, tag))
     |> assign(:posts, Blog.search_posts(tag, query))}
  end

  @impl true
  def handle_event("filter_tag", %{"tag" => tag}, socket) do
    next_query = if tag != "all", do: "", else: socket.assigns.query
    {:noreply, push_patch(socket, to: build_path(tag, next_query))}
  end

  def handle_event("clear_tag", _params, socket) do
    {:noreply, push_patch(socket, to: build_path("all", socket.assigns.query))}
  end

  def handle_event("clear_search", _params, socket) do
    {:noreply, push_patch(socket, to: build_path(socket.assigns.active_tag, ""))}
  end

  def handle_event("search", %{"q" => query}, socket) do
    {:noreply, push_patch(socket, to: build_path(socket.assigns.active_tag, query))}
  end

  defp build_path("all", ""), do: ~p"/blog"
  defp build_path("all", q), do: ~p"/blog?#{%{q: q}}"
  defp build_path(tag, ""), do: ~p"/blog?#{%{tag: tag}}"
  defp build_path(tag, q), do: ~p"/blog?#{%{tag: tag, q: q}}"

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/blog">
      <section class="hero-spotlight">
        <div class="hero-ambient-orb -top-12 -left-16 size-64" aria-hidden="true" />
        <div class="relative z-10 grid gap-6 lg:grid-cols-12 lg:items-end">
          <div class="lg:col-span-7 space-y-3 min-w-0">
            <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
              Field Notes &amp; Build Logs
            </p>
            <h1 class="site-heading text-4xl sm:text-5xl font-semibold tracking-tight leading-[1.08]">
              Blog
            </h1>
            <p class="site-muted text-base max-w-2xl leading-relaxed">
              Writeups for technical problems I have worked through and build notes from my projects.
            </p>
          </div>

          <div class="lg:col-span-5 bento-card p-4 sm:p-5 space-y-3 min-w-0">
            <form
              id="blog-search-form"
              phx-change="search"
              phx-submit="search"
              class="flex items-center gap-2"
            >
              <div class="relative flex-1 min-w-0">
                <.icon
                  name="hero-magnifying-glass-micro"
                  class="size-4 site-subtle pointer-events-none absolute left-3 top-1/2 -translate-y-1/2"
                />
                <input
                  type="search"
                  name="q"
                  value={@query}
                  phx-debounce="150"
                  placeholder="Search posts or tags (e.g. RustDesk, Pixel 8, #android)..."
                  aria-label="Search posts"
                  class="site-input w-full pl-9 pr-3.5 py-2 text-sm"
                />
              </div>

              <button
                :if={@query != ""}
                type="button"
                phx-click="clear_search"
                class="site-pill cursor-pointer px-3 py-2 font-mono text-xs shrink-0"
              >
                Clear
              </button>
            </form>

            <div class="flex flex-wrap items-center justify-between gap-2 text-xs font-mono">
              <span class="site-subtle">
                Showing {length(@posts)} of {@total_count} posts
              </span>

              <div
                :if={@active_tag != "all"}
                class="flex flex-wrap items-center gap-2"
              >
                <span class="site-subtle">Tag:</span>
                <button
                  type="button"
                  phx-click="clear_tag"
                  aria-label={"Remove tag filter ##{@active_tag}"}
                  class="site-pill-active cursor-pointer inline-flex items-center gap-1.5 px-2.5 py-0.5"
                >
                  <span>#{@active_tag}</span>
                  <span aria-hidden="true">&times;</span>
                </button>
              </div>
            </div>

            <div
              :if={@suggested_tags != []}
              id="tag-suggestions"
              aria-label="Matching tags"
              class="flex flex-wrap items-center gap-1.5 text-xs font-mono pt-1 border-t site-divider"
            >
              <span class="site-subtle">Matching tags:</span>
              <button
                :for={tag <- @suggested_tags}
                type="button"
                phx-click="filter_tag"
                phx-value-tag={tag}
                class="site-pill cursor-pointer px-2 py-0.5"
              >
                #{tag}
              </button>
            </div>
          </div>
        </div>
      </section>

      <section>
        <div
          :if={@posts == []}
          class="site-card-dashed site-subtle p-10 text-center text-sm"
        >
          No posts matched your search.
        </div>

        <ul class="grid gap-4 lg:grid-cols-2 lg:gap-5">
          <li
            :for={post <- @posts}
            class="site-card-interactive group p-5 sm:p-6 flex flex-col justify-between gap-4"
          >
            <div class="space-y-2.5 min-w-0">
              <div class="site-subtle flex flex-wrap items-center justify-between gap-2 font-mono text-xs">
                <div class="flex flex-wrap items-center gap-2">
                  <time datetime={Date.to_iso8601(post.date)}>{Date.to_iso8601(post.date)}</time>
                  <span>·</span>
                  <span>{post.reading_time_min} min read</span>
                </div>

                <div class="flex flex-wrap items-center gap-1.5">
                  <.link
                    :for={tag <- post.tags}
                    patch={~p"/blog?#{%{tag: tag}}"}
                    class="site-tag px-2 py-0.5 text-[11px] hover:opacity-85"
                  >
                    #{tag}
                  </.link>
                </div>
              </div>

              <h2 class="site-heading text-xl sm:text-2xl font-semibold tracking-tight">
                <.link
                  navigate={~p"/blog/#{post.id}"}
                  class="group-hover:site-accent-text hover:underline underline-offset-4 transition-colors"
                >
                  {post.title}
                </.link>
              </h2>

              <p class="site-muted text-sm sm:text-base leading-relaxed">
                {post.description}
              </p>
            </div>

            <div class="pt-1">
              <.link
                navigate={~p"/blog/#{post.id}"}
                class="site-accent-text inline-flex items-center gap-1 font-mono text-xs font-medium hover:underline"
              >
                <span>Read article</span>
                <span aria-hidden="true" class="transition-transform group-hover:translate-x-0.5">
                  &rarr;
                </span>
              </.link>
            </div>
          </li>
        </ul>
      </section>
    </Layouts.app>
    """
  end
end
