defmodule ZacharySiteWeb.WritingLive.Show do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    post = Blog.get_post_by_id!(id)

    {:ok,
     socket
     |> assign(:post, post)
     |> assign(:page_title, post.title)
     |> assign(:meta_description, post.description)
     |> assign(:canonical_url, post.canonical_url)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/blog">
      <article class="space-y-6">
        <div class="space-y-3 border-b border-slate-200 pb-6">
          <.link
            navigate={~p"/blog"}
            class="inline-block font-mono text-xs text-slate-500 hover:text-slate-900"
          >
            &larr; All Field Notes
          </.link>

          <h1 class="text-2xl sm:text-3xl font-bold tracking-tight text-slate-900">
            {@post.title}
          </h1>

          <div class="flex flex-wrap items-center gap-2 font-mono text-xs text-slate-500">
            <time datetime={Date.to_iso8601(@post.date)}>{Date.to_iso8601(@post.date)}</time>
            <span>·</span>
            <span>{@post.reading_time_min} min read</span>
            <span :if={@post.cross_post_target}>
              · Canonical for {@post.cross_post_target}
            </span>
          </div>

          <div class="flex flex-wrap gap-1.5 pt-1">
            <.link
              :for={tag <- @post.tags}
              navigate={~p"/blog?#{%{tag: tag}}"}
              class="rounded bg-slate-100 px-2 py-0.5 font-mono text-xs text-slate-700 hover:bg-slate-200"
            >
              #{tag}
            </.link>
          </div>
        </div>

        <div class="article-prose">
          {raw(@post.body)}
        </div>
      </article>

      <.live_component
        module={ZacharySiteWeb.NewsletterBox}
        id={"newsletter-post-#{@post.id}"}
        source={"post:#{@post.id}"}
      />
    </Layouts.app>
    """
  end
end
