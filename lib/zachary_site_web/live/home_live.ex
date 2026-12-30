defmodule ZacharySiteWeb.HomeLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Blog
  alias ZacharySite.Projects
  alias ZacharySite.Themes
  alias ZacharySiteWeb.SEO

  @principles [
    %{
      id: "self-hosted",
      label: "Self-Hosted",
      title: "Own the infrastructure, skip SaaS sprawl",
      body:
        "Lean Docker Compose stacks, reproducible firewall checklists, and predictable single-binary deployments you can understand end-to-end.",
      proof_label: "Read the RustDesk self-hosting checklist",
      proof_path: "/blog/self-hosting-rustdesk-docker-firewall-checklist"
    },
    %{
      id: "local-first",
      label: "Local-First",
      title: "Fast on-device state before the network",
      body:
        "Synchronous SQLite in WAL mode, UUIDv7 primary keys, and two-tier WebP photo pipelines so apps feel instantaneous even with zero signal.",
      proof_label: "Explore Restaurant Journal architecture",
      proof_path: "/projects/restaurant-journal"
    },
    %{
      id: "zero-bloat",
      label: "Zero Bloat",
      title: "Simple primitives, real-time reactivity",
      body:
        "Phoenix LiveView, Erlang :crypto envelope encryption, and browser-side PDF workflows without dragging heavy headless runtimes into production.",
      proof_label: "See Effortless Time Clock under the hood",
      proof_path: "/projects/effortless-time-clock"
    }
  ]

  @stack_nodes [
    %{
      id: "elixir",
      label: "Elixir",
      col: :left,
      note: "Fault-tolerant backends, pure-Elixir XLSX/CSV parsing, and envelope encryption."
    },
    %{
      id: "phoenix",
      label: "Phoenix LiveView",
      col: :left,
      note:
        "Real-time PubSub dashboards, shop-floor kiosks, and interactive tools like this site."
    },
    %{
      id: "postgres",
      label: "PostgreSQL",
      col: :left,
      note:
        "Multi-tenant timesheets, encrypted document records, and reliable relational schemas."
    },
    %{
      id: "docker",
      label: "Docker & Linux",
      col: :left,
      note: "Self-hosted VPS services, UFW rules, reverse proxies, and low-power lab nodes."
    },
    %{
      id: "react-native",
      label: "React Native",
      col: :right,
      note:
        "Cross-platform Android and iOS builds with Expo SDK, gestures, and native camera flows."
    },
    %{
      id: "typescript",
      label: "TypeScript",
      col: :right,
      note:
        "Strict repository boundaries and stale-request guards for mobile GPS & Places lookups."
    },
    %{
      id: "sqlite",
      label: "SQLite WAL",
      col: :right,
      note:
        "Offline-first local storage with versioned transactional migrations and sync-ready schemas."
    },
    %{
      id: "networking",
      label: "DNS & Ops",
      col: :right,
      note: "K-12 & small-team IT operations, MX/SPF/DMARC hardening, and endpoint reliability."
    }
  ]

  @featured_theme_ids ~w(light dark tokyo-midnight corgi aquarium aurora outrun crt-amber retro-os heavy-metal)

  @post_filters [
    %{id: "latest", label: "Latest", tags: nil},
    %{id: "projects", label: "Projects", tags: ["projects", "elixir", "phoenix", "saas"]},
    %{id: "mobile", label: "Mobile", tags: ["mobile", "android", "ios", "react-native"]},
    %{
      id: "infra",
      label: "Linux & Ops",
      tags: ["linux", "devops", "sysadmin", "self-hosting", "docker"]
    }
  ]

  @domains [
    %{
      icon: "hero-bolt",
      title: "Real-Time Web Apps",
      body:
        "Multi-tenant Phoenix LiveView systems with PubSub dashboards, passkeys, and zero-bloat single-container deploys."
    },
    %{
      icon: "hero-device-phone-mobile",
      title: "Offline-First Mobile",
      body:
        "React Native & Expo apps backed by synchronous SQLite WAL storage, foreground GPS matching, and crisp WebP media."
    },
    %{
      icon: "hero-server-stack",
      title: "Linux & Self-Hosting",
      body:
        "Practical Docker Compose stacks, firewall checklists, RustDesk relays, and dependable self-hosted infrastructure."
    },
    %{
      icon: "hero-shield-check",
      title: "Systems & Deliverability",
      body:
        "Day-to-day K-12 & small-team IT operations, identity cleanup, and MX / SPF / DMARC / CAA domain hardening."
    }
  ]

  @impl true
  def mount(_params, _session, socket) do
    all_posts = Blog.all_posts()
    featured_projects = Projects.featured_projects()
    recent_now_projects = Projects.recently_touched(2)
    latest_post = List.first(all_posts)
    all_themes = Themes.all()

    featured_themes =
      Enum.filter(@featured_theme_ids, fn id ->
        Enum.any?(all_themes, &(&1.id == id))
      end)
      |> Enum.map(fn id -> Enum.find(all_themes, &(&1.id == id)) end)

    timeline = build_timeline(all_posts)

    shot_indices =
      Map.new(featured_projects, fn project -> {project.slug, 0} end)

    {:ok,
     socket
     |> assign(:page_title, SEO.page_title(:home))
     |> assign(
       :meta_description,
       "Zachary Darland is a systems engineer and solo software builder writing about Linux infrastructure, self-hosting, and small software projects."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/")
     |> assign(:json_ld, SEO.person_json_ld())
     |> assign(:hero_tab, "now")
     |> assign(:active_principle_id, "self-hosted")
     |> assign(:active_stack_id, "elixir")
     |> assign(:active_post_filter, "latest")
     |> assign(:shot_indices, shot_indices)
     |> assign(:principles, @principles)
     |> assign(:stack_nodes, @stack_nodes)
     |> assign(:domains, @domains)
     |> assign(:post_filters, @post_filters)
     |> assign(:featured_themes, featured_themes)
     |> assign(:featured_projects, featured_projects)
     |> assign(:recent_now_projects, recent_now_projects)
     |> assign(:latest_post, latest_post)
     |> assign(:recent_posts, Enum.take(all_posts, 5))
     |> assign(:timeline, timeline)
     |> assign(:project_count, length(Projects.all_projects()))
     |> assign(:post_count, length(all_posts))
     |> assign(:theme_count, length(all_themes))
     |> assign(:scene_count, length(Themes.scene_themes()))}
  end

  @impl true
  def handle_event("select_hero_tab", %{"tab" => tab}, socket)
      when tab in ["now", "stack", "themes"] do
    {:noreply, assign(socket, :hero_tab, tab)}
  end

  def handle_event("select_principle", %{"id" => id}, socket) do
    if Enum.any?(@principles, &(&1.id == id)) do
      {:noreply, assign(socket, :active_principle_id, id)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("select_stack", %{"id" => id}, socket) do
    if Enum.any?(@stack_nodes, &(&1.id == id)) do
      {:noreply, assign(socket, :active_stack_id, id)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("select_shot", %{"slug" => slug, "index" => raw_idx}, socket) do
    case Integer.parse(raw_idx) do
      {idx, ""} when idx >= 0 ->
        {:noreply, update(socket, :shot_indices, &Map.put(&1, slug, idx))}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("filter_posts", %{"filter" => filter_id}, socket) do
    case Enum.find(@post_filters, &(&1.id == filter_id)) do
      nil ->
        {:noreply, socket}

      %{tags: nil} ->
        {:noreply,
         socket
         |> assign(:active_post_filter, filter_id)
         |> assign(:recent_posts, Blog.recent_posts(5))}

      %{tags: tags} ->
        tag_set = MapSet.new(tags)

        filtered =
          Blog.all_posts()
          |> Enum.filter(fn post -> Enum.any?(post.tags, &MapSet.member?(tag_set, &1)) end)
          |> Enum.take(5)

        {:noreply,
         socket
         |> assign(:active_post_filter, filter_id)
         |> assign(:recent_posts, filtered)}
    end
  end

  @impl true
  def render(assigns) do
    active_principle =
      Enum.find(assigns.principles, &(&1.id == assigns.active_principle_id)) ||
        hd(assigns.principles)

    active_stack =
      Enum.find(assigns.stack_nodes, &(&1.id == assigns.active_stack_id)) ||
        hd(assigns.stack_nodes)

    left_nodes = Enum.filter(assigns.stack_nodes, &(&1.col == :left))
    right_nodes = Enum.filter(assigns.stack_nodes, &(&1.col == :right))

    assigns =
      assigns
      |> assign(:active_principle, active_principle)
      |> assign(:active_stack, active_stack)
      |> assign(:left_nodes, left_nodes)
      |> assign(:right_nodes, right_nodes)

    ~H"""
    <Layouts.app flash={@flash} current_path="/">
      <%!-- 1. Top "Now" Ribbon + Asymmetric Kinetic Hero --%>
      <section id="home-hero" class="hero-spotlight space-y-6">
        <div
          class="hero-ambient-orb -top-20 -left-16 size-80"
          aria-hidden="true"
        />
        <div
          class="hero-ambient-orb top-12 right-0 size-72 opacity-60"
          aria-hidden="true"
        />

        <%!-- Live /now bar right at the top of the homepage --%>
        <div class="relative z-10 flex flex-wrap items-center justify-between gap-3">
          <.link
            id="home-now-ribbon"
            navigate={~p"/now"}
            class="now-ribbon group max-w-full"
          >
            <span class="live-pulse-dot" aria-hidden="true" />
            <span class="site-accent-text font-mono text-[11px] font-semibold uppercase tracking-wider shrink-0">
              Now
            </span>
            <span class="site-subtle font-mono text-[11px] hidden sm:inline" aria-hidden="true">
              ·
            </span>
            <span class="site-text text-xs truncate">
              Shipping Effortless Time Clock &amp; Restaurant Journal · M.S. CS @ WGU
            </span>
            <span class="site-accent-text font-mono text-xs font-medium shrink-0 transition-transform group-hover:translate-x-0.5">
              /now &rarr;
            </span>
          </.link>

          <span
            :if={@latest_post}
            class="site-subtle hidden md:inline-flex items-center gap-1.5 font-mono text-xs"
          >
            <.icon name="hero-calendar-days-micro" class="size-3.5" />
            <span>Updated {Calendar.strftime(@latest_post.date, "%b %-d, %Y")}</span>
          </span>
        </div>

        <div class="relative z-10 grid gap-8 xl:gap-12 lg:grid-cols-12 lg:items-center">
          <%!-- Left Hero Column --%>
          <div class="lg:col-span-7 min-w-0 space-y-6">
            <div class="space-y-3">
              <p class="site-accent-text font-mono text-xs sm:text-sm font-medium uppercase tracking-[0.14em]">
                Systems Engineer &amp; Solo Software Builder
              </p>

              <h1 class="site-heading text-4xl sm:text-6xl xl:text-7xl font-semibold tracking-tight leading-[1.03]">
                Zachary Darland
              </h1>

              <p class="site-text max-w-2xl text-base sm:text-lg xl:text-xl leading-relaxed">
                Running IT systems by day and shipping small software projects at night while
                finishing an M.S. in Computer Science.
              </p>
            </div>

            <div class="flex flex-wrap items-center gap-3">
              <.link
                navigate={~p"/projects"}
                class="sweep-btn inline-flex items-center gap-2 px-5 py-2.5 text-sm font-semibold"
              >
                <span>All Projects</span>
                <.icon name="hero-arrow-right-micro" class="size-4" />
              </.link>

              <.link
                navigate={~p"/blog"}
                class="site-btn-primary inline-flex items-center gap-2 px-5 py-2.5 text-sm font-medium"
              >
                <span>Blog &rarr;</span>
              </.link>

              <.link
                navigate={~p"/contact"}
                class="site-btn-secondary inline-flex items-center gap-1.5 px-4 py-2.5 text-sm font-medium"
              >
                <span>Let's Talk</span>
              </.link>
            </div>

            <div class="flex flex-wrap items-center gap-2.5 pt-1">
              <a
                href="https://github.com/ZacharyDarland/"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="GitHub profile"
                title="GitHub"
                class="social-icon-btn"
              >
                <svg viewBox="0 0 24 24" class="size-4 fill-current" aria-hidden="true">
                  <path d="M12 2C6.477 2 2 6.484 2 12.017c0 4.425 2.865 8.18 6.839 9.504.5.092.682-.217.682-.483 0-.237-.008-.868-.013-1.703-2.782.605-3.369-1.343-3.369-1.343-.454-1.158-1.11-1.466-1.11-1.466-.908-.62.069-.608.069-.608 1.003.07 1.53 1.032 1.53 1.032.892 1.53 2.341 1.088 2.91.832.092-.647.35-1.088.636-1.338-2.22-.253-4.555-1.113-4.555-4.951 0-1.093.39-1.988 1.029-2.688-.103-.253-.446-1.272.098-2.65 0 0 .84-.27 2.75 1.026A9.564 9.564 0 0 1 12 6.844a9.59 9.59 0 0 1 2.504.337c1.909-1.296 2.747-1.027 2.747-1.027.546 1.379.202 2.398.1 2.651.64.7 1.028 1.595 1.028 2.688 0 3.848-2.339 4.695-4.566 4.943.359.309.678.92.678 1.855 0 1.338-.012 2.419-.012 2.747 0 .268.18.58.688.482A10.02 10.02 0 0 0 22 12.017C22 6.484 17.522 2 12 2Z" />
                </svg>
              </a>
              <a
                href="https://x.com/ZacharyDarland"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="X profile"
                title="X"
                class="social-icon-btn"
              >
                <svg viewBox="0 0 24 24" class="size-3.5 fill-current" aria-hidden="true">
                  <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
                </svg>
              </a>
              <a
                href="https://www.linkedin.com/in/zdarland/"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="LinkedIn profile"
                title="LinkedIn"
                class="social-icon-btn"
              >
                <svg viewBox="0 0 24 24" class="size-4 fill-current" aria-hidden="true">
                  <path d="M19 3a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zm-.5 15.5v-5.3a3.26 3.26 0 0 0-3.26-3.26c-.85 0-1.84.52-2.28 1.3v-1.11h-2.79v8.37h2.79v-4.93c0-.77.62-1.4 1.39-1.4a1.4 1.4 0 0 1 1.4 1.4v4.93zM6.88 8.56a1.68 1.68 0 0 0 1.68-1.68c0-.93-.75-1.69-1.68-1.69a1.69 1.69 0 0 0-1.69 1.69c0 .93.76 1.68 1.69 1.68m1.39 9.94v-8.37H5.5v8.37z" />
                </svg>
              </a>
              <button
                type="button"
                data-copy-text="contact@zacharydarland.com"
                data-copy-success="Copied!"
                class="site-pill relative cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 font-mono text-xs"
              >
                <.icon name="hero-clipboard-document-micro" class="size-3.5 site-accent-text" />
                <span data-copy-label>Copy email</span>
              </button>
            </div>
          </div>

          <%!-- Right Hero Column: Interactive LiveView System Deck --%>
          <div class="lg:col-span-5 min-w-0">
            <div
              id="hero-console"
              phx-hook="ThemeQuickSync"
              class="bento-card min-w-0 p-4 sm:p-5 space-y-4"
            >
              <div
                class="bento-grid-pattern bento-mask-radial pointer-events-none absolute inset-0 opacity-60"
                aria-hidden="true"
              />

              <div class="relative z-10 flex flex-wrap items-center justify-between gap-2 border-b site-divider pb-3">
                <div class="flex items-center gap-1.5">
                  <span class="size-2.5 rounded-full bg-current site-accent-text opacity-90" />
                  <span class="site-subtle font-mono text-[11px] uppercase tracking-wider">
                    Live Workspace
                  </span>
                </div>

                <div class="inline-flex items-center gap-1" role="tablist" aria-label="Workspace tabs">
                  <button
                    :for={
                      {tab_id, tab_label} <- [
                        {"now", "Now"},
                        {"stack", "Stack"},
                        {"themes", "Themes"}
                      ]
                    }
                    id={"hero-tab-#{tab_id}"}
                    type="button"
                    role="tab"
                    aria-selected={to_string(@hero_tab == tab_id)}
                    phx-click="select_hero_tab"
                    phx-value-tab={tab_id}
                    class={[
                      "cursor-pointer px-2.5 py-1 font-mono text-[11px] font-medium transition-colors",
                      @hero_tab == tab_id && "site-pill-active",
                      @hero_tab != tab_id && "site-pill"
                    ]}
                  >
                    {tab_label}
                  </button>
                </div>
              </div>

              <div class="relative z-10 min-w-0 min-h-[15.5rem] flex flex-col justify-between">
                <%= cond do %>
                  <% @hero_tab == "now" -> %>
                    <div class="min-w-0 space-y-3.5">
                      <div class="flex items-baseline justify-between gap-2">
                        <p class="site-heading text-base font-semibold">Right Now</p>
                        <.link
                          navigate={~p"/now"}
                          class="site-accent-text font-mono text-[11px] hover:underline"
                        >
                          Full /now &rarr;
                        </.link>
                      </div>

                      <p class="site-muted text-xs leading-relaxed">
                        10–15 hrs/week nights &amp; weekends shipping focused builds alongside K-12
                        systems engineering and M.S. CS coursework at WGU.
                      </p>

                      <ul class="space-y-2">
                        <li
                          :for={project <- @recent_now_projects}
                          class="site-card p-3 flex items-center justify-between gap-3"
                        >
                          <div class="min-w-0">
                            <.link
                              navigate={~p"/projects/#{project.slug}"}
                              class="site-heading block text-xs font-semibold truncate hover:underline underline-offset-4"
                            >
                              {project.name}
                            </.link>
                            <p class="site-subtle font-mono text-[10px]">
                              {project.kind} · Updated {Date.to_iso8601(project.updated_at)}
                            </p>
                          </div>
                          <span class="site-badge-progress shrink-0 rounded-full px-2 py-0.5 font-mono text-[10px] font-medium">
                            {project.status_label}
                          </span>
                        </li>
                      </ul>
                    </div>

                    <div class="pt-3 mt-3 border-t site-divider flex items-center justify-between gap-2 text-xs min-w-0">
                      <span class="site-subtle font-mono text-[11px] min-w-0 truncate">
                        Off-clock: wife, corgis &amp; Nosotros Los Guapos
                      </span>
                      <button
                        type="button"
                        data-theme-quick="corgi"
                        class="site-accent-text cursor-pointer font-mono text-[11px] font-medium shrink-0 hover:underline"
                      >
                        Corgi mode &rarr;
                      </button>
                    </div>
                  <% @hero_tab == "stack" -> %>
                    <div class="space-y-3.5">
                      <p class="site-muted text-xs leading-relaxed">
                        Click a node to inspect how it powers my apps and self-hosted infrastructure:
                      </p>

                      <div class="flex flex-wrap gap-2">
                        <button
                          :for={node <- @stack_nodes}
                          type="button"
                          phx-click="select_stack"
                          phx-value-id={node.id}
                          aria-pressed={to_string(@active_stack.id == node.id)}
                          class="stack-node-chip cursor-pointer px-2.5 py-1 font-mono text-[11px] font-medium"
                        >
                          {node.label}
                        </button>
                      </div>

                      <div class="site-card p-3.5 space-y-1">
                        <p class="site-accent-text font-mono text-[11px] font-semibold uppercase tracking-wider">
                          {@active_stack.label}
                        </p>
                        <p class="site-text text-xs leading-relaxed">
                          {@active_stack.note}
                        </p>
                      </div>
                    </div>

                    <div class="pt-3 mt-3 border-t site-divider flex items-center justify-between gap-2 text-xs font-mono">
                      <span class="site-subtle text-[11px]">Zero JS framework bloat</span>
                      <.link
                        navigate={~p"/tools/dns-check"}
                        class="site-accent-text text-[11px] hover:underline"
                      >
                        Try live DNS tool &rarr;
                      </.link>
                    </div>
                  <% true -> %>
                    <div class="space-y-3.5">
                      <div class="flex items-center justify-between gap-2">
                        <p class="site-muted text-xs leading-relaxed">
                          Try any of the site's living themes right now:
                        </p>
                        <button
                          type="button"
                          data-theme-action="random"
                          class="site-pill cursor-pointer inline-flex items-center gap-1 px-2.5 py-1 font-mono text-[11px] shrink-0"
                        >
                          <.icon name="hero-sparkles-micro" class="size-3 site-accent-text" />
                          <span>Surprise</span>
                        </button>
                      </div>

                      <div class="grid grid-cols-2 gap-1.5">
                        <button
                          :for={theme <- @featured_themes}
                          type="button"
                          data-theme-quick={theme.id}
                          aria-pressed="false"
                          class="site-pill cursor-pointer px-2.5 py-1.5 text-left flex items-center justify-between gap-1.5 text-xs"
                        >
                          <span class="truncate font-medium text-[11px]">{theme.name}</span>
                          <span class="flex items-center -space-x-1 shrink-0" aria-hidden="true">
                            <span
                              :for={hex <- theme.swatches}
                              class="size-2.5 rounded-full border border-black/25"
                              style={"background-color: #{hex}"}
                            />
                          </span>
                        </button>
                      </div>
                    </div>

                    <div class="pt-3 mt-3 border-t site-divider flex items-center justify-between gap-2 font-mono text-[11px]">
                      <span class="site-subtle">{@scene_count} animated CSS/SVG scenes</span>
                      <button
                        type="button"
                        data-theme-action="next"
                        class="site-accent-text cursor-pointer font-medium hover:underline"
                      >
                        Next atmosphere &rarr;
                      </button>
                    </div>
                <% end %>
              </div>
            </div>
          </div>
        </div>
      </section>

      <%!-- 2. Animated Real-Data Signal Strip --%>
      <section
        id="home-metrics"
        aria-label="Site highlights"
        class="grid grid-cols-2 gap-3 sm:gap-4 lg:grid-cols-4"
        data-reveal
      >
        <div class="bento-card p-4 sm:p-5 space-y-1">
          <p
            class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight font-mono"
            data-count-to={@project_count}
          >
            {@project_count}
          </p>
          <p class="site-heading text-xs font-semibold">Active &amp; Live Builds</p>
          <p class="site-subtle text-xs">Web app, mobile app &amp; ops utility</p>
        </div>

        <div class="bento-card p-4 sm:p-5 space-y-1">
          <p
            class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight font-mono"
            data-count-to={@post_count}
          >
            {@post_count}
          </p>
          <p class="site-heading text-xs font-semibold">Technical Field Notes</p>
          <p class="site-subtle text-xs">Linux, Docker, Elixir &amp; mobile logs</p>
        </div>

        <div class="bento-card p-4 sm:p-5 space-y-1">
          <p
            class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight font-mono"
            data-count-to={@theme_count}
          >
            {@theme_count}
          </p>
          <p class="site-heading text-xs font-semibold">Living Site Themes</p>
          <p class="site-subtle text-xs">{@scene_count} animated scenes loaded on demand</p>
        </div>

        <div class="bento-card p-4 sm:p-5 space-y-1">
          <p class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight font-mono">
            10–15h
          </p>
          <p class="site-heading text-xs font-semibold">Weekly Build Cadence</p>
          <p class="site-subtle text-xs">Nights &amp; weekends alongside M.S. CS</p>
        </div>
      </section>

      <%!-- 3. Signature Asymmetric Bento Grid --%>
      <section id="home-bento" class="space-y-5" data-reveal>
        <div class="flex flex-col gap-1 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
              Short Profile
            </p>
            <h2 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight">
              How I build &amp; operate
            </h2>
          </div>
          <p class="site-subtle font-mono text-xs">
            Interactive tiles · click nodes, switch modes, copy email
          </p>
        </div>

        <div class="grid gap-4 lg:gap-5 xl:gap-6 md:grid-cols-6 lg:grid-cols-12">
          <%!-- Bento 1: Interactive Engineering Principles --%>
          <div class="bento-card group/bento min-w-0 md:col-span-6 lg:col-span-7 p-6 sm:p-7 xl:p-8 flex flex-col justify-between gap-6">
            <div
              class="bento-dot-pattern bento-mask-radial pointer-events-none absolute inset-0 opacity-65"
              aria-hidden="true"
            />
            <div class="relative z-10 space-y-4">
              <div class="flex flex-wrap items-center justify-between gap-2">
                <span class="site-subtle font-mono text-xs uppercase tracking-wider">
                  Engineering Approach
                </span>
                <div class="flex flex-wrap gap-1.5">
                  <button
                    :for={p <- @principles}
                    id={"principle-btn-#{p.id}"}
                    type="button"
                    phx-click="select_principle"
                    phx-value-id={p.id}
                    aria-pressed={to_string(@active_principle.id == p.id)}
                    class={[
                      "cursor-pointer px-2.5 py-1 font-mono text-[11px] font-medium",
                      @active_principle.id == p.id && "site-pill-active",
                      @active_principle.id != p.id && "site-pill"
                    ]}
                  >
                    {p.label}
                  </button>
                </div>
              </div>

              <div class="space-y-2 transition-transform duration-200 group-hover/bento:translate-x-1">
                <h3 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight leading-snug">
                  {@active_principle.title}
                </h3>
                <p class="site-text text-sm sm:text-base leading-relaxed max-w-2xl">
                  {@active_principle.body}
                </p>
              </div>
            </div>

            <div class="relative z-10 pt-3 border-t site-divider flex items-center justify-between gap-3">
              <.link
                navigate={@active_principle.proof_path}
                class="site-accent-text font-mono text-xs font-medium hover:underline inline-flex items-center gap-1.5"
              >
                <span>{@active_principle.proof_label}</span>
                <span aria-hidden="true">&rarr;</span>
              </.link>
              <span class="site-subtle font-mono text-[11px] hidden sm:inline">
                Built &amp; shipped solo
              </span>
            </div>
          </div>

          <%!-- Bento 2: Flowing Signal Tech Stack --%>
          <div class="bento-card group/bento min-w-0 md:col-span-6 lg:col-span-5 p-6 flex flex-col justify-between gap-5">
            <div class="space-y-1 transition-transform duration-200 group-hover/bento:translate-x-1">
              <p class="site-subtle font-mono text-xs">Primary Tech Stack</p>
              <h3 class="site-heading text-xl sm:text-2xl font-semibold tracking-tight">
                Elixir, React Native &amp; Linux
              </h3>
            </div>

            <div class="grid grid-cols-2 gap-x-5 gap-y-3 py-1">
              <div class="flex flex-col gap-3">
                <div :for={{node, idx} <- Enum.with_index(@left_nodes)} class="relative">
                  <button
                    type="button"
                    phx-click="select_stack"
                    phx-value-id={node.id}
                    aria-pressed={to_string(@active_stack.id == node.id)}
                    class="stack-node-chip w-full cursor-pointer px-2.5 py-2 font-mono text-[11px] sm:text-xs font-medium truncate"
                  >
                    {node.label}
                  </button>
                  <span
                    :if={idx < length(@left_nodes) - 1}
                    aria-hidden="true"
                    class="signal-flow-y pointer-events-none absolute left-1/2 top-full h-3 w-px -translate-x-1/2"
                  />
                  <span
                    aria-hidden="true"
                    class="signal-flow-x pointer-events-none absolute left-full top-1/2 h-px w-5 -translate-y-1/2"
                  />
                </div>
              </div>

              <div class="flex flex-col gap-3">
                <div :for={{node, idx} <- Enum.with_index(@right_nodes)} class="relative">
                  <button
                    type="button"
                    phx-click="select_stack"
                    phx-value-id={node.id}
                    aria-pressed={to_string(@active_stack.id == node.id)}
                    class="stack-node-chip w-full cursor-pointer px-2.5 py-2 font-mono text-[11px] sm:text-xs font-medium truncate"
                  >
                    {node.label}
                  </button>
                  <span
                    :if={idx < length(@right_nodes) - 1}
                    aria-hidden="true"
                    class="signal-flow-y pointer-events-none absolute left-1/2 top-full h-3 w-px -translate-x-1/2"
                  />
                </div>
              </div>
            </div>

            <p class="site-muted text-xs leading-relaxed border-t site-divider pt-3">
              <span class="site-accent-text font-mono font-semibold">{@active_stack.label}:</span>
              {" "}
              {@active_stack.note}
            </p>
          </div>

          <%!-- Bento 3: Atmosphere Playground --%>
          <div class="bento-card group/bento min-w-0 md:col-span-3 lg:col-span-5 p-6 flex flex-col justify-between gap-4">
            <div class="space-y-1.5 transition-transform duration-200 group-hover/bento:translate-x-1">
              <div class="flex items-center justify-between gap-2">
                <p class="site-subtle font-mono text-xs">Living Site Worlds</p>
                <span class="site-badge-live rounded-full px-2 py-0.5 font-mono text-[10px] font-medium">
                  16 Themes
                </span>
              </div>
              <h3 class="site-heading text-xl font-semibold tracking-tight">
                Change the entire atmosphere
              </h3>
              <p class="site-muted text-xs leading-relaxed">
                From calm paper editorial to roaming corgis, deep-sea sharks, aurora skies, and
                Windows 95 bevels — loaded on demand with zero overhead.
              </p>
            </div>

            <div class="flex flex-wrap gap-1.5">
              <button
                :for={
                  {id, label} <- [
                    {"corgi", "Corgi Time"},
                    {"aquarium", "Aquarium"},
                    {"aurora", "Aurora"},
                    {"outrun", "Outrun"},
                    {"crt-amber", "CRT Amber"},
                    {"retro-os", "Retro OS"}
                  ]
                }
                type="button"
                data-theme-quick={id}
                aria-pressed="false"
                class="site-pill cursor-pointer px-2.5 py-1 font-mono text-[11px]"
              >
                {label}
              </button>
            </div>

            <div class="flex items-center justify-between gap-2 pt-2 border-t site-divider">
              <button
                type="button"
                data-theme-action="random"
                class="site-accent-text cursor-pointer inline-flex items-center gap-1.5 font-mono text-xs font-medium hover:underline"
              >
                <.icon name="hero-sparkles-micro" class="size-3.5" />
                <span>Shuffle atmosphere</span>
              </button>
              <.link
                navigate={~p"/blog/introducing-corgi-time-theme"}
                class="site-subtle hover:site-heading font-mono text-[11px] hover:underline"
              >
                How Corgi Park works &rarr;
              </.link>
            </div>
          </div>

          <%!-- Bento 4: Day Job, Graduate Study & Live Ops Utility --%>
          <div class="bento-card group/bento min-w-0 md:col-span-3 lg:col-span-7 p-6 flex flex-col justify-between gap-5">
            <div class="space-y-2.5 transition-transform duration-200 group-hover/bento:translate-x-1">
              <p class="site-subtle font-mono text-xs">Systems, Study &amp; Live Utilities</p>
              <h3 class="site-heading text-xl sm:text-2xl font-semibold tracking-tight">
                School IT infrastructure, self-hosted ops &amp; M.S. in Computer Science
              </h3>
              <p class="site-text text-sm leading-relaxed max-w-2xl">
                By day I keep school networks, endpoints, and Linux/Docker infrastructure humming.
                At night I study toward my M.S. in Computer Science at WGU and ship practical tools
                that solve real small-team bottlenecks.
              </p>
            </div>

            <div class="flex flex-wrap items-center justify-between gap-3 pt-3 border-t site-divider">
              <div class="flex flex-wrap gap-1.5">
                <span class="site-tag px-2 py-0.5 font-mono text-[11px]">MX / SPF / DMARC</span>
                <span class="site-tag px-2 py-0.5 font-mono text-[11px]">Docker Compose</span>
                <span class="site-tag px-2 py-0.5 font-mono text-[11px]">WGU M.S. CS</span>
              </div>

              <.link
                navigate={~p"/tools/dns-check"}
                class="site-accent-text font-mono text-xs font-medium hover:underline"
              >
                Launch live MX/SPF/DMARC inspector &rarr;
              </.link>
            </div>
          </div>

          <%!-- Bento 5: Direct /now Snapshot --%>
          <div class="bento-card group/bento min-w-0 md:col-span-3 lg:col-span-6 p-6 flex flex-col justify-between gap-4">
            <div class="space-y-2 transition-transform duration-200 group-hover/bento:translate-x-1">
              <p class="site-accent-text inline-flex items-center gap-2 font-mono text-xs font-medium">
                <span class="live-pulse-dot" aria-hidden="true" />
                <span>The Inside Scoop · /now</span>
              </p>
              <h3 class="site-heading text-xl font-semibold tracking-tight">
                See what's actively on the workbench
              </h3>
              <p class="site-muted text-sm leading-relaxed">
                Track my current build rhythm, every project marked in progress, and any blog posts
                published in the last week on the /now page.
              </p>
            </div>

            <div class="pt-2">
              <.link
                navigate={~p"/now"}
                class="site-btn-secondary inline-flex items-center gap-2 px-4 py-2 text-xs font-mono font-medium"
              >
                <span>Open /now page</span>
                <span aria-hidden="true">&rarr;</span>
              </.link>
            </div>
          </div>

          <%!-- Bento 6: Interactive Copy Email / Contact CTA (Radnaabazar signature card) --%>
          <div class="bento-card bento-card-accent group/bento min-w-0 md:col-span-3 lg:col-span-6 p-6 flex flex-col justify-between gap-5">
            <div
              class="bento-grid-pattern bento-mask-radial pointer-events-none absolute inset-0 opacity-50"
              aria-hidden="true"
            />
            <div class="relative z-10 space-y-2 transition-transform duration-200 group-hover/bento:translate-x-1">
              <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
                Consulting &amp; Questions
              </p>
              <h3 class="site-heading text-xl sm:text-2xl font-semibold tracking-tight">
                Want to ask a question or talk shop?
              </h3>
              <p class="site-muted text-sm leading-relaxed">
                Available for select Linux/self-hosting, DNS deliverability, and small-team IT
                consulting engagements.
              </p>
            </div>

            <div class="relative z-10 flex flex-wrap items-center gap-2.5">
              <button
                id="home-copy-email-btn"
                type="button"
                data-copy-text="contact@zacharydarland.com"
                data-copy-success="Email address copied!"
                class="site-btn-primary relative cursor-pointer inline-flex items-center gap-2 px-4 py-2.5 text-xs sm:text-sm font-medium"
              >
                <.icon name="hero-clipboard-document-check-micro" class="size-4" />
                <span data-copy-label>Copy my email address</span>
              </button>

              <.link
                navigate={~p"/contact"}
                class="site-btn-secondary inline-flex items-center gap-1.5 px-4 py-2.5 text-xs sm:text-sm font-medium"
              >
                <span>Contact form &rarr;</span>
              </.link>
            </div>
          </div>
        </div>
      </section>

      <%!-- 4. Active Projects — Interactive Visual Showcase with Perspective Frames --%>
      <section id="home-projects" class="space-y-6" data-reveal>
        <div class="site-divider flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between border-b pb-3">
          <div>
            <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
              Selected Builds
            </p>
            <h2 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight">
              Active Projects
            </h2>
          </div>
          <.link
            navigate={~p"/projects"}
            class="site-accent-text font-mono text-xs font-medium hover:underline"
          >
            All projects &rarr;
          </.link>
        </div>

        <div class="grid gap-6 xl:gap-8 lg:grid-cols-2">
          <.project_showcase_card
            :for={project <- @featured_projects}
            project={project}
            shot_index={Map.get(@shot_indices, project.slug, 0)}
          />
        </div>
      </section>

      <%!-- 5. Focus Domains & Scroll-Reactive Build Timeline --%>
      <section
        id="home-journey"
        class="grid gap-10 xl:grid-cols-12 xl:items-start xl:gap-10"
        data-reveal
      >
        <div class="space-y-5 xl:col-span-7 min-w-0">
          <div>
            <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
              Core Domains
            </p>
            <h2 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight">
              What I work on
            </h2>
          </div>

          <div class="grid gap-4 sm:grid-cols-2">
            <div
              :for={domain <- @domains}
              class="site-card-interactive p-5 sm:p-6 flex items-start gap-4"
            >
              <div
                class="shrink-0 flex items-center justify-center size-10 rounded-lg border site-divider"
                style="background-color: var(--accent-soft)"
              >
                <.icon name={domain.icon} class="size-5 site-accent-text" />
              </div>
              <div class="space-y-1.5 min-w-0">
                <h3 class="site-heading text-base sm:text-lg font-semibold">{domain.title}</h3>
                <p class="site-muted text-sm leading-relaxed">{domain.body}</p>
              </div>
            </div>
          </div>
        </div>

        <div class="space-y-5 xl:col-span-5 min-w-0">
          <div class="flex flex-col gap-1 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
                Ship Log
              </p>
              <h2 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight">
                Recent build timeline
              </h2>
            </div>
            <.link
              navigate={~p"/blog"}
              class="site-accent-text font-mono text-xs font-medium hover:underline"
            >
              Full archive &rarr;
            </.link>
          </div>

          <div class="timeline-list space-y-6" data-timeline>
            <div class="timeline-rail" aria-hidden="true">
              <div class="timeline-rail-fill" />
            </div>

            <div
              :for={entry <- @timeline}
              class="relative"
            >
              <span class="timeline-node" aria-hidden="true" />
              <div class="bento-card p-5 space-y-3">
                <div class="flex flex-wrap items-center justify-between gap-2">
                  <span class="site-accent-text font-mono text-xs font-semibold uppercase tracking-wider">
                    {entry.month_label}
                  </span>
                  <span class="site-subtle font-mono text-[11px]">
                    {length(entry.posts)} {if length(entry.posts) == 1, do: "note", else: "notes"}
                  </span>
                </div>

                <ul class="site-divider divide-y">
                  <li
                    :for={post <- entry.posts}
                    class="site-divider py-2.5 first:pt-0 last:pb-0 flex flex-col gap-1 sm:flex-row sm:items-baseline sm:justify-between"
                  >
                    <.link
                      navigate={~p"/blog/#{post.id}"}
                      class="site-heading text-sm font-medium hover:site-accent-text hover:underline underline-offset-4 transition-colors"
                    >
                      {post.title}
                    </.link>
                    <span class="site-subtle font-mono text-[11px] shrink-0">
                      {Date.to_iso8601(post.date)} · {post.reading_time_min} min
                    </span>
                  </li>
                </ul>
              </div>
            </div>
          </div>
        </div>
      </section>

      <%!-- 6. Recent Posts with Instant LiveView Topic Filter --%>
      <section id="home-writing" class="space-y-5" data-reveal>
        <div class="site-divider flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between border-b pb-3">
          <div>
            <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
              Writing
            </p>
            <h2 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight">
              Recent Posts
            </h2>
          </div>

          <div class="flex flex-wrap items-center gap-2">
            <button
              :for={filter <- @post_filters}
              id={"home-post-filter-#{filter.id}"}
              type="button"
              phx-click="filter_posts"
              phx-value-filter={filter.id}
              aria-pressed={to_string(@active_post_filter == filter.id)}
              class={[
                "cursor-pointer px-2.5 py-1 font-mono text-xs",
                @active_post_filter == filter.id && "site-pill-active",
                @active_post_filter != filter.id && "site-pill"
              ]}
            >
              {filter.label}
            </button>
            <.link
              navigate={~p"/blog"}
              class="site-accent-text ml-1 font-mono text-xs font-medium hover:underline"
            >
              All posts &rarr;
            </.link>
          </div>
        </div>

        <div class="grid gap-4 lg:grid-cols-2">
          <.link
            :for={post <- @recent_posts}
            navigate={~p"/blog/#{post.id}"}
            class="site-card-interactive group p-5 sm:p-6 flex flex-col justify-between gap-4 h-full"
          >
            <div class="space-y-2 min-w-0">
              <div class="flex flex-wrap items-center gap-2 font-mono text-[11px] site-subtle">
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
              <h3 class="site-heading text-lg xl:text-xl font-semibold group-hover:site-accent-text group-hover:underline underline-offset-4 transition-colors">
                {post.title}
              </h3>
              <p class="site-muted text-sm leading-relaxed line-clamp-2">
                {post.description}
              </p>
            </div>

            <span class="site-accent-text font-mono text-xs font-medium shrink-0 inline-flex items-center gap-1 transition-transform group-hover:translate-x-1">
              Read article &rarr;
            </span>
          </.link>
        </div>
      </section>

      <%!-- 7. Newsletter --%>
      <.live_component module={ZacharySiteWeb.NewsletterBox} id="newsletter-home" source="home" />
    </Layouts.app>
    """
  end

  attr :project, :map, required: true
  attr :shot_index, :integer, default: 0

  defp project_showcase_card(assigns) do
    shots = assigns.project.screenshots
    safe_idx = if shots == [], do: 0, else: rem(assigns.shot_index, length(shots))
    active_shot = Enum.at(shots, safe_idx)
    primary_external = Enum.find(assigns.project.links, &(&1.primary? and &1.external?))

    assigns =
      assigns
      |> assign(:shots, shots)
      |> assign(:safe_idx, safe_idx)
      |> assign(:active_shot, active_shot)
      |> assign(:primary_external, primary_external)

    ~H"""
    <article class="bento-card flex flex-col justify-between overflow-hidden">
      <%!-- Visual Preview Stage --%>
      <div
        :if={@active_shot}
        class="bento-grid-pattern relative p-5 sm:p-6 border-b site-divider flex flex-col items-center justify-center gap-3 lg:h-[360px] xl:h-[410px]"
      >
        <div class="tilt-stage w-full flex justify-center">
          <.link
            navigate={~p"/projects/#{@project.slug}"}
            data-tilt
            data-tilt-max="3.5"
            class="tilt-card block w-full"
            aria-label={"Inspect #{@project.name}"}
          >
            <%= if @active_shot.orientation == :portrait do %>
              <div class="device-frame-phone mx-auto max-w-[195px] xl:max-w-[230px]">
                <div class="device-frame-phone-screen">
                  <img
                    src={@active_shot.src}
                    alt={@active_shot.alt}
                    width={@active_shot.width}
                    height={@active_shot.height}
                    loading="lazy"
                    class="w-full h-[230px] lg:h-[260px] xl:h-[300px] object-cover object-top block"
                  />
                </div>
              </div>
            <% else %>
              <div class="device-frame-browser mx-auto">
                <div class="device-frame-bar">
                  <span class="device-frame-dot" />
                  <span class="device-frame-dot" />
                  <span class="device-frame-dot" />
                  <span class="site-subtle ml-2 font-mono text-[10px] truncate">
                    {if @primary_external, do: @primary_external.label, else: @project.slug}
                  </span>
                </div>
                <img
                  src={@active_shot.src}
                  alt={@active_shot.alt}
                  width={@active_shot.width}
                  height={@active_shot.height}
                  loading="lazy"
                  class="w-full h-[215px] lg:h-[260px] xl:h-[310px] object-cover object-top block"
                />
              </div>
            <% end %>
          </.link>
        </div>

        <div :if={length(@shots) > 1} class="flex items-center gap-1.5">
          <button
            :for={{_shot, idx} <- Enum.with_index(@shots)}
            id={"shot-switch-#{@project.slug}-#{idx}"}
            type="button"
            phx-click="select_shot"
            phx-value-slug={@project.slug}
            phx-value-index={idx}
            aria-pressed={to_string(@safe_idx == idx)}
            class={[
              "cursor-pointer px-2.5 py-0.5 font-mono text-[11px]",
              @safe_idx == idx && "site-pill-active",
              @safe_idx != idx && "site-pill"
            ]}
          >
            View {idx + 1}
          </button>
        </div>
      </div>

      <%!-- Card Body --%>
      <div class="p-6 flex-1 flex flex-col justify-between gap-5">
        <div class="space-y-3">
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

          <h3 class="site-heading text-2xl font-semibold tracking-tight">
            <.link
              navigate={~p"/projects/#{@project.slug}"}
              class="hover:site-accent-text hover:underline underline-offset-4 transition-colors"
            >
              {@project.name}
            </.link>
          </h3>

          <p class="site-muted text-sm leading-relaxed">
            {@project.summary}
          </p>

          <div class="flex flex-wrap gap-1.5 pt-1">
            <span
              :for={tech <- @project.stack}
              class="site-tag px-2 py-0.5 font-mono text-[11px]"
            >
              {tech}
            </span>
          </div>
        </div>

        <div class="site-divider border-t pt-4 flex flex-wrap items-center justify-between gap-3 font-mono text-xs font-medium">
          <.link
            navigate={~p"/projects/#{@project.slug}"}
            class="site-accent-text inline-flex items-center gap-1 hover:underline"
          >
            <span>Explore case study</span>
            <span aria-hidden="true">&rarr;</span>
          </.link>

          <a
            :if={@primary_external}
            href={@primary_external.url}
            target="_blank"
            rel="noopener noreferrer"
            class="site-subtle hover:site-heading inline-flex items-center gap-1 hover:underline"
          >
            <span>{@primary_external.label}</span>
            <span aria-hidden="true">&nearr;</span>
          </a>
        </div>
      </div>
    </article>
    """
  end

  defp build_timeline(posts) do
    posts
    |> Enum.group_by(fn post -> {post.date.year, post.date.month} end)
    |> Enum.sort_by(fn {ym, _posts} -> ym end, :desc)
    |> Enum.map(fn {{year, month}, month_posts} ->
      sample_date = Date.new!(year, month, 1)

      %{
        month_label: Calendar.strftime(sample_date, "%B %Y"),
        posts: Enum.sort_by(month_posts, & &1.date, {:desc, Date})
      }
    end)
  end
end
