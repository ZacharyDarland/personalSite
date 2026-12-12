defmodule ZacharySiteWeb.WritingLive.Index do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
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
     |> assign(:posts, Blog.all_posts())}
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
      <section class="space-y-4">
        <div class="space-y-2">
          <h1 class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight">
            Blog
          </h1>
          <p class="site-muted text-sm sm:text-base max-w-2xl">
            Writeups for technical problems I have worked through and build notes from my projects.
          </p>
        </div>

        <div class="space-y-2.5 max-w-md">
          <form id="blog-search-form" phx-change="search" phx-submit="search">
            <input
              type="search"
              name="q"
              value={@query}
              phx-debounce="150"
              placeholder="Search posts or tags (e.g. RustDesk, Pixel 8, #android)..."
              aria-label="Search posts"
              class="site-input w-full px-3.5 py-2 text-sm"
            />
          </form>

          <div
            :if={@active_tag != "all"}
            class="flex flex-wrap items-center gap-2 text-xs font-mono"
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

          <div
            :if={@suggested_tags != []}
            id="tag-suggestions"
            aria-label="Matching tags"
            class="flex flex-wrap items-center gap-1.5 text-xs font-mono"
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
      </section>

      <section>
        <div
          :if={@posts == []}
          class="site-card-dashed site-subtle p-8 text-center text-sm"
        >
          No posts matched your search.
        </div>

        <ul class="site-divider divide-y">
          <li :for={post <- @posts} class="site-divider py-5 first:pt-0">
            <div class="site-subtle flex flex-wrap items-center gap-2 font-mono text-xs">
              <time datetime={Date.to_iso8601(post.date)}>{Date.to_iso8601(post.date)}</time>
              <span>·</span>
              <span>{post.reading_time_min} min read</span>
              <.link
                :for={tag <- post.tags}
                patch={~p"/blog?#{%{tag: tag}}"}
                class="site-tag px-1.5 py-0.5 hover:opacity-85"
              >
                #{tag}
              </.link>
            </div>
            <h2 class="site-heading mt-1.5 text-xl font-semibold">
              <.link
                navigate={~p"/blog/#{post.id}"}
                class="hover:underline underline-offset-4"
              >
                {post.title}
              </.link>
            </h2>
            <p class="site-muted mt-1 text-sm leading-relaxed">
              {post.description}
            </p>
          </li>
        </ul>
      </section>
    </Layouts.app>
    """
  end
end
