defmodule ZacharySiteWeb.ToolsLive.Index do
  use ZacharySiteWeb, :live_view

  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("Tools"))
     |> assign(
       :meta_description,
       "Small online utilities built for sysadmins, small teams, and everyday ops checks."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/tools")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/tools">
      <section class="space-y-3">
        <h1 class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight">
          Tools
        </h1>
        <p class="site-muted text-sm sm:text-base max-w-2xl">
          Small, zero-login utilities built for day-to-day sysadmin and ops checks.
        </p>
      </section>

      <section class="max-w-2xl space-y-4">
        <.link
          navigate={~p"/tools/dns-check"}
          class="site-card-interactive group block p-6 space-y-3"
        >
          <div class="flex flex-wrap items-center justify-between gap-2">
            <span class="site-badge-live inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 font-mono text-[11px] font-medium">
              <span class="size-1.5 rounded-full bg-current" /> Live · Zero Login
            </span>
            <span class="site-subtle font-mono text-xs">/tools/dns-check</span>
          </div>
          <h2 class="site-heading text-xl font-semibold group-hover:underline underline-offset-4">
            DNS &amp; Email Hygiene Checker
          </h2>
          <p class="site-muted text-sm leading-relaxed">
            Inspect MX, SPF, DMARC, and CAA records for any domain in real time with plain-English
            remediation notes. Powered by Erlang's built-in resolver with nothing logged or stored.
          </p>
          <div class="flex flex-wrap items-center justify-between gap-2 pt-1">
            <div class="flex flex-wrap gap-1.5 font-mono text-[11px]">
              <span class="site-tag px-2 py-0.5">MX</span>
              <span class="site-tag px-2 py-0.5">SPF</span>
              <span class="site-tag px-2 py-0.5">DMARC</span>
              <span class="site-tag px-2 py-0.5">CAA</span>
            </div>
            <span class="site-accent-text font-mono text-xs font-medium">
              Open tool &rarr;
            </span>
          </div>
        </.link>
      </section>
    </Layouts.app>
    """
  end
end
