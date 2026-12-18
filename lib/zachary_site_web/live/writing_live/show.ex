defmodule ZacharySiteWeb.WritingLive.Show do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    post = Blog.get_post_by_id!(id)
    adjacent = Blog.adjacent_posts(post.id)

    {:ok,
     socket
     |> assign(:post, post)
     |> assign(:adjacent, adjacent)
     |> assign(:page_title, SEO.page_title(post.title))
     |> assign(:meta_description, post.description)
     |> assign(:canonical_url, post.canonical_url)
     |> assign(:og_type, "article")
     |> assign(:published_at, Date.to_iso8601(post.date))
     |> assign(:json_ld, SEO.blog_posting_json_ld(post))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/blog">
      <div class="grid gap-8 xl:gap-10 lg:grid-cols-[minmax(0,1fr)_17rem] xl:grid-cols-[minmax(0,1fr)_19rem] lg:items-start">
        <article class="min-w-0 space-y-8">
          <div class="bento-card p-6 sm:p-8 space-y-4">
            <.link
              navigate={~p"/blog"}
              class="site-subtle hover:site-accent-text inline-block font-mono text-xs hover:underline underline-offset-4 transition-colors"
            >
              &larr; All Posts
            </.link>

            <h1 class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight leading-tight">
              {@post.title}
            </h1>

            <div class="site-subtle flex flex-wrap items-center gap-2 font-mono text-xs">
              <time datetime={Date.to_iso8601(@post.date)}>{Date.to_iso8601(@post.date)}</time>
              <span>·</span>
              <span>{@post.reading_time_min} min read</span>
              <span :if={valid_cross_post?(@post.cross_post_target)}>
                · Canonical for {@post.cross_post_target}
              </span>
            </div>

            <div class="flex flex-wrap gap-1.5 pt-1">
              <.link
                :for={tag <- @post.tags}
                navigate={~p"/blog?#{%{tag: tag}}"}
                class="site-tag px-2.5 py-0.5 font-mono text-xs hover:opacity-85"
              >
                #{tag}
              </.link>
            </div>
          </div>

          <div
            id={"article-prose-#{@post.id}"}
            phx-hook="ArticleEnhancements"
            class="article-prose site-card p-6 sm:p-8"
          >
            {raw(@post.body)}
          </div>
        </article>

        <aside class="hidden lg:block lg:sticky lg:top-24 space-y-4">
          <div id="article-toc-card" hidden class="site-card p-4 space-y-2.5">
            <p class="site-accent-text font-mono text-[11px] uppercase tracking-wider font-semibold">
              On this page
            </p>
            <ul id="article-toc-list" class="space-y-0.5" />
          </div>

          <div class="site-card p-4 space-y-2.5 text-xs">
            <p class="site-subtle font-mono text-[11px] uppercase tracking-wider">Quick actions</p>
            <div class="flex flex-col gap-1.5 font-mono">
              <a
                href="#main-content"
                class="site-muted hover:site-accent-text transition-colors hover:underline"
              >
                &uarr; Back to top
              </a>
              <.link
                navigate={~p"/blog"}
                class="site-muted hover:site-accent-text transition-colors hover:underline"
              >
                &larr; All posts
              </.link>
              <.link
                navigate={~p"/now"}
                class="site-muted hover:site-accent-text transition-colors hover:underline"
              >
                Read /now &rarr;
              </.link>
            </div>
          </div>
        </aside>
      </div>

      <nav
        :if={@adjacent.newer || @adjacent.older}
        aria-label="Post navigation"
        class="site-divider grid gap-4 border-t pt-6 sm:grid-cols-2"
      >
        <div>
          <.link
            :if={@adjacent.newer}
            navigate={~p"/blog/#{@adjacent.newer.id}"}
            class="site-card-interactive group block p-5 h-full space-y-1.5"
          >
            <p class="site-subtle font-mono text-xs">&larr; Newer</p>
            <p class="site-heading text-sm font-semibold group-hover:site-accent-text group-hover:underline underline-offset-4 transition-colors">
              {@adjacent.newer.title}
            </p>
          </.link>
        </div>
        <div>
          <.link
            :if={@adjacent.older}
            navigate={~p"/blog/#{@adjacent.older.id}"}
            class="site-card-interactive group block p-5 h-full space-y-1.5 sm:text-right"
          >
            <p class="site-subtle font-mono text-xs">Older &rarr;</p>
            <p class="site-heading text-sm font-semibold group-hover:site-accent-text group-hover:underline underline-offset-4 transition-colors">
              {@adjacent.older.title}
            </p>
          </.link>
        </div>
      </nav>

      <.live_component
        module={ZacharySiteWeb.NewsletterBox}
        id={"newsletter-post-#{@post.id}"}
        source={"post:#{@post.id}"}
      />
    </Layouts.app>
    """
  end

  defp valid_cross_post?(target) when is_binary(target) do
    trimmed = String.trim(target)
    trimmed != "" and String.downcase(trimmed) != "company blog"
  end

  defp valid_cross_post?(_), do: false
end
