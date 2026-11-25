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
       "Note-to-future-me technical tutorials on DevOps, Linux, cybersecurity, school IT operations, and Elixir/Phoenix."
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
          <h1 class="text-2xl sm:text-3xl font-bold tracking-tight text-slate-900">
            Field Notes &amp; Tutorials
          </h1>
          <p class="text-sm sm:text-base text-slate-600 max-w-2xl">
            Writeups for interesting issues I've come across and build logs from my projects
          </p>
        </div>

        <form phx-change="search" phx-submit="search" class="max-w-md">
          <input
            type="search"
            name="q"
            value={@query}
            phx-debounce="150"
            placeholder="Search posts (e.g. RustDesk, GWS, Canvas)..."
            aria-label="Search posts"
            class="w-full rounded-md border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 placeholder:text-slate-400 focus:border-[#15803D] focus:outline-none"
          />
        </form>

        <div class="flex flex-wrap gap-2">
          <button
            type="button"
            phx-click="filter_tag"
            phx-value-tag="all"
            class={[
              "cursor-pointer rounded-md px-2.5 py-1 font-mono text-xs border transition-colors",
              @active_tag == "all" && "bg-[#15803D] text-white border-[#15803D]",
              @active_tag != "all" &&
                "bg-white text-slate-700 border-slate-300 hover:border-slate-400"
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
              "cursor-pointer rounded-md px-2.5 py-1 font-mono text-xs border transition-colors",
              @active_tag == tag && "bg-[#15803D] text-white border-[#15803D]",
              @active_tag != tag &&
                "bg-white text-slate-700 border-slate-300 hover:border-slate-400"
            ]}
          >
            #{tag}
          </button>
        </div>
      </section>

      <section>
        <div
          :if={@posts == []}
          class="rounded-lg border border-dashed border-slate-300 bg-white/60 p-8 text-center text-sm text-slate-500"
        >
          No posts matched your filter.
        </div>

        <ul class="divide-y divide-slate-200">
          <li :for={post <- @posts} class="py-5 first:pt-0">
            <div class="flex flex-wrap items-center gap-2 font-mono text-xs text-slate-500">
              <time datetime={Date.to_iso8601(post.date)}>{Date.to_iso8601(post.date)}</time>
              <span>·</span>
              <span>{post.reading_time_min} min read</span>
              <span :for={tag <- post.tags} class="rounded bg-slate-100 px-1.5 py-0.5 text-slate-700">
                #{tag}
              </span>
            </div>
            <h2 class="mt-1.5 text-lg font-semibold text-slate-900">
              <.link
                navigate={~p"/blog/#{post.id}"}
                class="hover:text-[#15803D] transition-colors"
              >
                {post.title}
              </.link>
            </h2>
            <p class="mt-1 text-sm leading-relaxed text-slate-600">
              {post.description}
            </p>
          </li>
        </ul>
      </section>
    </Layouts.app>
    """
  end
end
