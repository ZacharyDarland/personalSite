defmodule ZacharySiteWeb.ToolsLive.Index do
  use ZacharySiteWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Tools")
     |> assign(
       :meta_description,
       "Small online utilities built for a variety of occasions."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/tools")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/tools">
      <section class="space-y-3">
        <h1 class="site-heading text-2xl sm:text-3xl font-bold tracking-tight">
          Free Sysadmin &amp; Ops Tools
        </h1>
        <p class="site-muted text-sm sm:text-base max-w-2xl">
          Small online utilities built for a variety of occasions.
        </p>
      </section>

      <section class="grid gap-4 sm:grid-cols-2">
        <.link
          navigate={~p"/tools/dns-check"}
          class="site-card-interactive group block p-5 space-y-2"
        >
          <div class="flex items-center justify-between">
            <span class="site-accent-text font-mono text-xs">LIVE · ZERO LOGIN</span>
            <span class="site-subtle font-mono text-xs">/tools/dns-check</span>
          </div>
          <h2 class="site-heading text-lg font-semibold group-hover:underline underline-offset-4">
            DNS &amp; Email Hygiene Checker
          </h2>
          <p class="site-muted text-sm">
            Inspect MX, SPF, DMARC, and CAA records for any domain in real time with plain-English
            remediation notes.
          </p>
        </.link>
      </section>
    </Layouts.app>
    """
  end
end
