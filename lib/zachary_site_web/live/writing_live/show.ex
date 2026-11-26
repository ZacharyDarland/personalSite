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
        <div class="site-divider space-y-3 border-b pb-6">
          <.link
            navigate={~p"/blog"}
            class="site-subtle inline-block font-mono text-xs hover:underline underline-offset-4"
          >
            &larr; All Field Notes
          </.link>

          <h1 class="site-heading text-2xl sm:text-3xl font-bold tracking-tight">
            {@post.title}
          </h1>

          <div class="site-subtle flex flex-wrap items-center gap-2 font-mono text-xs">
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
              class="site-tag px-2 py-0.5 font-mono text-xs hover:opacity-85"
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
