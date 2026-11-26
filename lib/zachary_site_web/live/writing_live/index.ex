defmodule ZacharySiteWeb.WritingLive.Index do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Writing")
     |> assign(
       :meta_description,
       "Writeups for interesting issues I've come across and build logs from my projects."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/blog")
     |> assign(:all_tags, Blog.all_tags())
     |> assign(:active_tag, "all")
     |> assign(:query, "")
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
     |> assign(:posts, Blog.search_posts(tag, query))}
  end

  @impl true
  def handle_event("filter_tag", %{"tag" => tag}, socket) do
    {:noreply, push_patch(socket, to: build_path(tag, socket.assigns.query))}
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
          <h1 class="site-heading text-2xl sm:text-3xl font-bold tracking-tight">
            Field Notes &amp; Tutorials
          </h1>
          <p class="site-muted text-sm sm:text-base max-w-2xl">
            Writeups for interesting issues I've come across and build logs from my projects
          </p>
        </div>

        <form id="blog-search-form" phx-change="search" phx-submit="search" class="max-w-md">
          <input
            type="search"
            name="q"
            value={@query}
            phx-debounce="150"
            placeholder="Search posts (e.g. RustDesk, Pixel 8, Linux)..."
            aria-label="Search posts"
            class="site-input w-full px-3 py-2 text-sm"
          />
        </form>

        <div class="flex flex-wrap gap-2">
          <button
            type="button"
            phx-click="filter_tag"
            phx-value-tag="all"
            class={[
              "cursor-pointer px-2.5 py-1 font-mono text-xs transition-colors",
              @active_tag == "all" && "site-pill-active",
              @active_tag != "all" && "site-pill"
            ]}
          >
            all
          </button>
          <button
            :for={tag <- @all_tags}
            type="button"
            phx-click="filter_tag"
            phx-value-tag={tag}
            class={[
              "cursor-pointer px-2.5 py-1 font-mono text-xs transition-colors",
              @active_tag == tag && "site-pill-active",
              @active_tag != tag && "site-pill"
            ]}
          >
            #{tag}
          </button>
        </div>
      </section>

      <section>
        <div
          :if={@posts == []}
          class="site-card-dashed site-subtle p-8 text-center text-sm"
        >
          No posts matched your filter.
        </div>

        <ul class="site-divider divide-y">
          <li :for={post <- @posts} class="site-divider py-5 first:pt-0">
            <div class="site-subtle flex flex-wrap items-center gap-2 font-mono text-xs">
              <time datetime={Date.to_iso8601(post.date)}>{Date.to_iso8601(post.date)}</time>
              <span>·</span>
              <span>{post.reading_time_min} min read</span>
              <span :for={tag <- post.tags} class="site-tag px-1.5 py-0.5">
                #{tag}
              </span>
            </div>
            <h2 class="site-heading mt-1.5 text-lg font-semibold">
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
