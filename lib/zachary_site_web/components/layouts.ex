defmodule ZacharySiteWeb.Layouts do
  @moduledoc """
  Calm Minimalist Craftsman application layouts.
  """
  use ZacharySiteWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :current_path, :string, default: "/"
  attr :current_scope, :map, default: nil

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <div class="min-h-screen flex flex-col">
      <header class="border-b border-slate-200 bg-[#FAF9F6]/90 backdrop-blur-sm">
        <div class="mx-auto flex max-w-3xl items-center justify-between px-4 py-4 sm:px-6">
          <.link
            navigate={~p"/"}
            class="font-semibold tracking-tight text-slate-900 hover:text-[#15803D] transition-colors"
          >
            Zachary Darland
          </.link>

          <nav aria-label="Main navigation" class="flex items-center gap-4 sm:gap-6 text-sm">
            <.nav_link
              navigate={~p"/projects"}
              label="Projects"
              active={@current_path == "/projects"}
            />
            <.nav_link
              navigate={~p"/blog"}
              label="Writing"
              active={String.starts_with?(@current_path, "/blog")}
            />
            <.nav_link
              navigate={~p"/tools"}
              label="Tools"
              active={String.starts_with?(@current_path, "/tools")}
            />
            <.nav_link navigate={~p"/now"} label="Now" active={@current_path == "/now"} />
          </nav>
        </div>
      </header>

      <main class="flex-1 px-4 py-10 sm:px-6 sm:py-12">
        <div class="mx-auto max-w-3xl space-y-12">
          {render_slot(@inner_block)}
        </div>
      </main>

      <footer class="border-t border-slate-200 bg-[#FAF9F6]">
        <div class="mx-auto max-w-3xl px-4 py-8 sm:px-6 text-xs text-slate-600 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div class="flex flex-wrap items-center gap-x-4 gap-y-1 font-mono">
            <a
              href="https://github.com/ZacharyDarland/"
              target="_blank"
              rel="noopener noreferrer"
              class="hover:text-slate-900 underline underline-offset-4"
            >
              GitHub
            </a>
            <a
              href="https://x.com/ZacharyDarland"
              target="_blank"
              rel="noopener noreferrer"
              class="hover:text-slate-900 underline underline-offset-4"
            >
              X
            </a>
            <a
              href="https://www.linkedin.com/in/zdarland/"
              target="_blank"
              rel="noopener noreferrer"
              class="hover:text-slate-900 underline underline-offset-4"
            >
              LinkedIn
            </a>
            <a href="/rss.xml" class="hover:text-slate-900 underline underline-offset-4">
              RSS
            </a>
            <a href="/llms.txt" class="hover:text-slate-900 underline underline-offset-4">
              /llms.txt
            </a>
            <a href="/sitemap.xml" class="hover:text-slate-900 underline underline-offset-4">
              Sitemap
            </a>
          </div>
          <p class="text-slate-500">
            Systems &amp; IT consulting available for small teams.
          </p>
        </div>
      </footer>

      <.flash_group flash={@flash} />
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
      class={[
        "transition-colors",
        @active && "font-semibold text-[#15803D]",
        !@active && "text-slate-600 hover:text-slate-900"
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

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end
end
