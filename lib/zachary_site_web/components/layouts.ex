defmodule ZacharySiteWeb.Layouts do
  @moduledoc """
  Theme-aware application layouts with responsive navigation, scroll progress indicator,
  keyboard Command Palette (Cmd/Ctrl+K), and the header Theme picker.
  """
  use ZacharySiteWeb, :html

  alias ZacharySite.Blog
  alias ZacharySite.Projects
  alias ZacharySite.Themes

  embed_templates "layouts/*"

  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :current_path, :string, default: "/"
  attr :current_scope, :map, default: nil
  attr :container, :atom, default: :wide, values: [:wide, :narrow]

  slot :inner_block, required: true

  def app(assigns) do
    assigns = assign(assigns, :theme_groups, Themes.grouped())

    ~H"""
    <div class="min-h-screen flex flex-col">
      <div class="scroll-progress-bar" aria-hidden="true" />

      <a
        href="#main-content"
        class="sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50 site-btn-primary px-3.5 py-2 text-xs font-medium shadow-md"
      >
        Skip to content
      </a>

      <header id="site-header" class="site-header sticky top-0 z-30 backdrop-blur-md">
        <div class="mx-auto flex max-w-[100rem] items-center justify-between gap-x-4 gap-y-2 px-4 py-3.5 max-sm:flex-wrap max-sm:py-2.5 sm:px-6 lg:px-10 xl:px-12">
          <.link
            navigate={~p"/"}
            class="site-heading group inline-flex items-baseline gap-0.5 text-lg font-semibold tracking-tight hover:opacity-90 transition-opacity shrink-0 max-sm:order-1"
          >
            <span>Zachary Darland</span>
            <span class="site-accent-text text-xl leading-none font-bold">.</span>
          </.link>

          <nav
            aria-label="Main navigation"
            class="ml-auto flex items-center gap-1 sm:gap-2 text-sm max-sm:order-3 max-sm:ml-0 max-sm:w-full max-sm:justify-between max-sm:border-t max-sm:pt-2 max-sm:site-divider"
          >
            <.nav_link navigate={~p"/"} label="Home" active={@current_path == "/"} />
            <.nav_link navigate={~p"/now"} label="Now" active={@current_path == "/now"} />
            <.nav_link
              navigate={~p"/blog"}
              label="Blog"
              active={String.starts_with?(@current_path, "/blog")}
            />
            <.nav_link
              navigate={~p"/projects"}
              label="Projects"
              active={String.starts_with?(@current_path, "/projects")}
            />
            <.nav_link
              navigate={~p"/tools"}
              label="Tools"
              active={String.starts_with?(@current_path, "/tools")}
            />
          </nav>

          <div class="flex items-center gap-2 shrink-0 max-sm:order-2">
            <button
              id="open-command-palette-btn"
              type="button"
              data-open-cmd
              aria-label="Open quick jump menu (Command K)"
              class="site-pill cursor-pointer inline-flex items-center gap-1.5 px-2.5 py-1.5 text-xs font-medium select-none"
            >
              <.icon name="hero-magnifying-glass-micro" class="size-3.5 opacity-80" />
              <span class="hidden md:inline site-muted">Jump</span>
              <kbd class="hidden sm:inline-block rounded border site-divider px-1 py-0.5 font-mono text-[10px] leading-none site-subtle">
                ⌘K
              </kbd>
            </button>

            <.theme_picker theme_groups={@theme_groups} />
          </div>
        </div>
      </header>

      <main id="main-content" class="flex-1 min-w-0 px-4 py-8 sm:px-6 lg:px-10 xl:px-12 sm:py-12">
        <div class={[
          "site-main-shell mx-auto space-y-14 sm:space-y-16",
          @container == :wide && "max-w-[100rem]",
          @container == :narrow && "max-w-5xl"
        ]}>
          {render_slot(@inner_block)}
        </div>
      </main>

      <footer class="site-footer mt-8">
        <div class="mx-auto max-w-[100rem] px-4 py-10 sm:px-6 lg:px-10 xl:px-12 space-y-6">
          <div class="flex flex-col gap-6 sm:flex-row sm:items-center sm:justify-between">
            <div class="space-y-1.5">
              <.link
                navigate={~p"/"}
                class="site-heading inline-flex items-baseline gap-0.5 text-base font-semibold tracking-tight"
              >
                <span>Zachary Darland</span>
                <span class="site-accent-text text-lg leading-none font-bold">.</span>
              </.link>
              <p class="site-subtle text-xs max-w-sm leading-relaxed">
                Systems engineering, self-hosted Linux tooling, and small software shipped with care.
              </p>
            </div>

            <div class="flex flex-wrap items-center gap-2">
              <button
                type="button"
                data-copy-text="contact@zacharydarland.com"
                data-copy-success="Email copied!"
                class="site-pill relative cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 font-mono text-xs"
              >
                <.icon name="hero-envelope-micro" class="size-3.5 site-accent-text" />
                <span data-copy-label>contact@zacharydarland.com</span>
              </button>

              <button
                type="button"
                data-theme-action="random"
                class="site-pill cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 font-mono text-xs"
                title="Switch to a random site theme"
              >
                <.icon name="hero-sparkles-micro" class="size-3.5 site-accent-text" />
                <span>Shuffle theme</span>
              </button>
            </div>
          </div>

          <div class="site-divider border-t pt-5 text-xs flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div class="flex flex-wrap items-center gap-x-4 gap-y-2 font-mono">
              <a
                href="https://github.com/ZacharyDarland/"
                target="_blank"
                rel="noopener noreferrer"
                class="hover:underline underline-offset-4 transition-colors"
              >
                GitHub
              </a>
              <a
                href="https://x.com/ZacharyDarland"
                target="_blank"
                rel="noopener noreferrer"
                class="hover:underline underline-offset-4 transition-colors"
              >
                X
              </a>
              <a
                href="https://www.linkedin.com/in/zdarland/"
                target="_blank"
                rel="noopener noreferrer"
                class="hover:underline underline-offset-4 transition-colors"
              >
                LinkedIn
              </a>
              <.link navigate={~p"/contact"} class="hover:underline underline-offset-4">
                Contact
              </.link>
              <.link navigate={~p"/sitemap"} class="hover:underline underline-offset-4">
                Sitemap
              </.link>
            </div>
            <.link
              navigate={~p"/contact"}
              class="site-subtle hover:site-accent-text hover:underline underline-offset-4 transition-colors"
            >
              Systems &amp; IT consulting for small teams &rarr;
            </.link>
          </div>
        </div>
      </footer>

      <.flash_group flash={@flash} />
    </div>
    """
  end

  attr :theme_groups, :list, required: true

  defp theme_picker(assigns) do
    ~H"""
    <details id="theme-picker-menu" class="relative">
      <summary class="site-pill list-none cursor-pointer inline-flex items-center gap-1.5 px-2.5 py-1.5 text-xs font-medium select-none">
        <span
          class="size-2 rounded-full shrink-0"
          style="background-color: var(--accent)"
          aria-hidden="true"
        />
        <span>Theme</span>
        <.icon name="hero-chevron-down-micro" class="size-3.5 opacity-75" />
      </summary>

      <div
        aria-label="Choose theme"
        class="theme-menu-panel absolute right-0 mt-2 w-64 max-w-[calc(100vw-2rem)] max-h-[75vh] overflow-y-auto p-2 z-50 space-y-2.5"
      >
        <div class="flex items-center justify-between gap-2 px-1.5 pt-0.5">
          <span class="site-subtle font-mono text-[10px] uppercase tracking-wider">
            16 Atmospheres
          </span>
          <button
            type="button"
            data-theme-action="random"
            class="site-accent-text cursor-pointer inline-flex items-center gap-1 font-mono text-[11px] font-medium hover:underline"
          >
            <.icon name="hero-sparkles-micro" class="size-3" />
            <span>Random</span>
          </button>
        </div>

        <div
          :for={{group_name, themes} <- @theme_groups}
          class={[
            "space-y-0.5",
            group_name != "Default" && "site-divider border-t pt-2"
          ]}
        >
          <p
            :if={group_name == "Default"}
            class="site-subtle px-2 pt-1 font-mono text-[10px] uppercase tracking-wider"
          >
            {group_name}
          </p>
          <button
            :for={theme <- themes}
            type="button"
            aria-pressed="false"
            data-theme-option={theme.id}
            data-theme-name={theme.name}
            onclick={"window.ZDTheme && window.ZDTheme.set('#{theme.id}')"}
            class="theme-option-btn w-full cursor-pointer rounded px-2 py-1.5 text-left flex items-center justify-between gap-2 transition-colors"
          >
            <div class="flex items-center gap-1.5 min-w-0">
              <span class="text-xs font-medium truncate">{theme.name}</span>
              <.icon
                name="hero-check-micro"
                class="theme-option-check site-accent-text size-3.5 shrink-0"
              />
            </div>

            <div class="flex items-center -space-x-1 shrink-0" aria-hidden="true">
              <span
                :for={hex <- theme.swatches}
                class="size-3 rounded-full border border-black/25"
                style={"background-color: #{hex}"}
              />
            </div>
          </button>
        </div>
      </div>
    </details>
    """
  end

  @doc """
  Renders the global keyboard Command Palette (Cmd/Ctrl+K) outside the LiveView
  root container so it persists cleanly across navigations with zero diff overhead.
  """
  def command_palette(assigns) do
    assigns =
      assigns
      |> assign_new(:themes, fn -> Themes.all() end)
      |> assign_new(:projects, fn -> Projects.all_projects() end)
      |> assign_new(:posts, fn -> Blog.all_posts() end)

    ~H"""
    <div
      id="site-command-palette"
      class="cmd-palette-backdrop"
      role="dialog"
      aria-modal="true"
      aria-label="Quick navigation and theme switcher"
      hidden
    >
      <div class="cmd-palette-dialog">
        <div class="site-divider flex items-center gap-2.5 border-b px-4 py-3">
          <.icon name="hero-magnifying-glass" class="size-4 site-accent-text shrink-0" />
          <input
            type="search"
            data-cmd-input
            placeholder="Jump to a page, project, post, or theme..."
            aria-label="Search commands"
            class="w-full bg-transparent text-sm site-heading placeholder:site-subtle focus:outline-none"
          />
          <button
            type="button"
            data-close-cmd
            aria-label="Close quick jump menu"
            class="site-subtle hover:site-heading cursor-pointer rounded border site-divider px-1.5 py-0.5 font-mono text-[10px]"
          >
            ESC
          </button>
        </div>

        <div class="overflow-y-auto p-2.5 space-y-4">
          <div data-cmd-group class="space-y-1">
            <p class="site-subtle px-2 font-mono text-[10px] uppercase tracking-wider">
              Navigate
            </p>
            <.link
              navigate={~p"/"}
              data-cmd-item
              data-cmd-search="home start landing overview"
              class="cmd-item"
            >
              <span class="inline-flex items-center gap-2 text-sm font-medium">
                <.icon name="hero-home-micro" class="size-4 site-accent-text" /> Home
              </span>
              <span class="site-subtle font-mono text-xs">/</span>
            </.link>
            <.link
              navigate={~p"/now"}
              data-cmd-item
              data-cmd-search="now current focus snapshot updates"
              class="cmd-item"
            >
              <span class="inline-flex items-center gap-2 text-sm font-medium">
                <.icon name="hero-clock-micro" class="size-4 site-accent-text" /> Now
              </span>
              <span class="site-subtle font-mono text-xs">/now</span>
            </.link>
            <.link
              navigate={~p"/projects"}
              data-cmd-item
              data-cmd-search="projects software apps builds portfolio"
              class="cmd-item"
            >
              <span class="inline-flex items-center gap-2 text-sm font-medium">
                <.icon name="hero-squares-2x2-micro" class="size-4 site-accent-text" /> Projects
              </span>
              <span class="site-subtle font-mono text-xs">/projects</span>
            </.link>
            <.link
              navigate={~p"/blog"}
              data-cmd-item
              data-cmd-search="blog writing articles posts notes"
              class="cmd-item"
            >
              <span class="inline-flex items-center gap-2 text-sm font-medium">
                <.icon name="hero-document-text-micro" class="size-4 site-accent-text" /> Blog
              </span>
              <span class="site-subtle font-mono text-xs">/blog</span>
            </.link>
            <.link
              navigate={~p"/tools/dns-check"}
              data-cmd-item
              data-cmd-search="tools dns checker mx spf dmarc caa email hygiene lookup"
              class="cmd-item"
            >
              <span class="inline-flex items-center gap-2 text-sm font-medium">
                <.icon name="hero-wrench-screwdriver-micro" class="size-4 site-accent-text" />
                DNS Inspector Tool
              </span>
              <span class="site-subtle font-mono text-xs">/tools/dns-check</span>
            </.link>
            <.link
              navigate={~p"/contact"}
              data-cmd-item
              data-cmd-search="contact consulting email inquiry hire systems it"
              class="cmd-item"
            >
              <span class="inline-flex items-center gap-2 text-sm font-medium">
                <.icon name="hero-envelope-micro" class="size-4 site-accent-text" />
                Contact &amp; Consulting
              </span>
              <span class="site-subtle font-mono text-xs">/contact</span>
            </.link>
          </div>

          <div data-cmd-group class="space-y-1">
            <p class="site-subtle px-2 font-mono text-[10px] uppercase tracking-wider">
              Featured Builds
            </p>
            <.link
              :for={project <- Enum.filter(@projects, & &1.featured)}
              navigate={~p"/projects/#{project.slug}"}
              data-cmd-item
              data-cmd-search={"project #{project.name} #{project.kind} #{Enum.join(project.stack, " ")}"}
              class="cmd-item"
            >
              <span class="inline-flex items-center gap-2 text-sm font-medium truncate">
                <.icon name="hero-cube-micro" class="size-4 site-accent-text shrink-0" />
                <span class="truncate">{project.name}</span>
              </span>
              <span class="site-subtle font-mono text-xs shrink-0">{project.kind}</span>
            </.link>
          </div>

          <div data-cmd-group class="space-y-1">
            <p class="site-subtle px-2 font-mono text-[10px] uppercase tracking-wider">
              Recent Writing
            </p>
            <.link
              :for={post <- @posts}
              navigate={~p"/blog/#{post.id}"}
              data-cmd-item
              data-cmd-search={"post blog #{post.title} #{Enum.join(post.tags, " ")}"}
              class="cmd-item"
            >
              <span class="text-sm font-medium truncate">{post.title}</span>
              <span class="site-subtle font-mono text-[11px] shrink-0">
                {post.reading_time_min}m
              </span>
            </.link>
          </div>

          <div data-cmd-group class="space-y-1">
            <p class="site-subtle px-2 font-mono text-[10px] uppercase tracking-wider">
              Switch Theme
            </p>
            <button
              :for={theme <- @themes}
              type="button"
              data-cmd-item
              data-cmd-theme={theme.id}
              data-cmd-search={"theme atmosphere style #{theme.name} #{theme.id}"}
              class="cmd-item"
            >
              <span class="text-sm font-medium truncate">Theme: {theme.name}</span>
              <span class="flex items-center -space-x-1 shrink-0" aria-hidden="true">
                <span
                  :for={hex <- theme.swatches}
                  class="size-3 rounded-full border border-black/25"
                  style={"background-color: #{hex}"}
                />
              </span>
            </button>
          </div>

          <p data-cmd-empty hidden class="site-subtle py-6 text-center text-xs font-mono">
            No matching pages, posts, or themes.
          </p>
        </div>

        <div class="site-divider border-t px-4 py-2 flex items-center justify-between text-[11px] font-mono site-subtle">
          <span>↑↓ Navigate · ↵ Open</span>
          <span>ESC Close</span>
        </div>
      </div>
    </div>
    """
  end

  attr :navigate, :string, required: true
  attr :label, :string, required: true
  attr :active, :boolean, default: false

  defp nav_link(assigns) do
    ~H"""
    <.link
      navigate={@navigate}
      aria-current={@active && "page"}
      class={[
        "nav-pill-link",
        @active && "site-accent-text font-semibold",
        !@active && "site-muted"
      ]}
    >
      {@label}
    </.link>
    """
  end

  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />
    </div>
    """
  end
end
