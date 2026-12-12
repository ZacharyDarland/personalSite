defmodule ZacharySiteWeb.Layouts do
  @moduledoc """
  Theme-aware application layouts with accessible navigation, skip link,
  and the header Theme picker.
  """
  use ZacharySiteWeb, :html

  alias ZacharySite.Themes

  embed_templates "layouts/*"

  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :current_path, :string, default: "/"
  attr :current_scope, :map, default: nil

  slot :inner_block, required: true

  def app(assigns) do
    assigns = assign(assigns, :theme_groups, Themes.grouped())

    ~H"""
    <div class="min-h-screen flex flex-col">
      <a
        href="#main-content"
        class="sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50 site-btn-primary px-3.5 py-2 text-xs font-medium shadow-md"
      >
        Skip to content
      </a>

      <header class="site-header sticky top-0 z-30 backdrop-blur-sm">
        <div class="mx-auto flex max-w-3xl items-center justify-between gap-x-5 gap-y-1.5 px-4 py-4 max-sm:flex-wrap max-sm:py-2.5 sm:px-6">
          <.link
            navigate={~p"/"}
            class="site-heading font-semibold tracking-tight hover:opacity-80 transition-opacity shrink-0 max-sm:order-1"
          >
            Zachary Darland
          </.link>

          <nav
            aria-label="Main navigation"
            class="ml-auto flex items-center gap-5 text-sm max-sm:order-3 max-sm:ml-0 max-sm:w-full max-sm:justify-between max-sm:gap-2"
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

          <div class="shrink-0 max-sm:order-2">
            <.theme_picker theme_groups={@theme_groups} />
          </div>
        </div>
      </header>

      <main id="main-content" class="flex-1 min-w-0 px-4 py-10 sm:px-6 sm:py-12">
        <div class="site-main-shell mx-auto max-w-3xl space-y-12">
          {render_slot(@inner_block)}
        </div>
      </main>

      <footer class="site-footer">
        <div class="mx-auto max-w-3xl px-4 py-8 sm:px-6 text-xs flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div class="flex flex-wrap items-center gap-x-4 gap-y-1 font-mono">
            <a
              href="https://github.com/ZacharyDarland/"
              target="_blank"
              rel="noopener noreferrer"
              class="hover:underline underline-offset-4"
            >
              GitHub
            </a>
            <a
              href="https://x.com/ZacharyDarland"
              target="_blank"
              rel="noopener noreferrer"
              class="hover:underline underline-offset-4"
            >
              X
            </a>
            <a
              href="https://www.linkedin.com/in/zdarland/"
              target="_blank"
              rel="noopener noreferrer"
              class="hover:underline underline-offset-4"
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
            class="site-subtle hover:underline underline-offset-4 transition-colors"
          >
            Systems &amp; IT consulting for small teams &rarr;
          </.link>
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
      <summary class="site-pill list-none cursor-pointer inline-flex items-center gap-1.5 px-2.5 py-1 text-xs font-medium select-none">
        <span>Theme</span>
        <.icon name="hero-chevron-down-micro" class="size-3.5 opacity-75" />
      </summary>

      <div
        aria-label="Choose theme"
        class="theme-menu-panel absolute right-0 mt-2 w-60 max-w-[calc(100vw-2rem)] max-h-[75vh] overflow-y-auto p-2 z-50 space-y-2.5"
      >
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

  attr :navigate, :string, required: true
  attr :label, :string, required: true
  attr :active, :boolean, default: false

  defp nav_link(assigns) do
    ~H"""
    <.link
      navigate={@navigate}
      aria-current={@active && "page"}
      class={[
        "transition-colors",
        @active && "font-semibold site-accent-text",
        !@active && "site-muted hover:opacity-80"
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
