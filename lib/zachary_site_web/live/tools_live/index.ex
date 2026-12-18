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
      <section class="hero-spotlight space-y-4">
        <div class="hero-ambient-orb -top-12 -left-16 size-64" aria-hidden="true" />
        <div class="relative z-10 space-y-3">
          <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
            Zero-Login Utilities
          </p>
          <h1 class="site-heading text-4xl sm:text-5xl font-semibold tracking-tight leading-[1.08]">
            Tools
          </h1>
          <p class="site-muted text-base max-w-2xl leading-relaxed">
            Small, zero-login utilities built for day-to-day sysadmin and ops checks.
          </p>
        </div>
      </section>

      <section class="grid gap-6 lg:grid-cols-12" data-reveal>
        <.link
          navigate={~p"/tools/dns-check"}
          class="bento-card bento-card-accent group lg:col-span-8 p-6 sm:p-8 flex flex-col justify-between gap-6"
        >
          <div class="space-y-4">
            <div class="flex flex-wrap items-center justify-between gap-2">
              <span class="site-badge-live inline-flex items-center gap-1.5 rounded-full px-3 py-0.5 font-mono text-[11px] font-medium">
                <span class="size-1.5 rounded-full bg-current" /> Live · Zero Login
              </span>
              <span class="site-subtle font-mono text-xs">/tools/dns-check</span>
            </div>

            <h2 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight group-hover:site-accent-text group-hover:underline underline-offset-4 transition-colors">
              DNS &amp; Email Hygiene Checker
            </h2>

            <p class="site-text text-sm sm:text-base leading-relaxed max-w-2xl">
              Inspect MX, SPF, DMARC, and CAA records for any domain in real time with plain-English
              remediation notes. Powered by Erlang's built-in resolver with nothing logged or stored.
            </p>
          </div>

          <div class="flex flex-wrap items-center justify-between gap-3 pt-4 border-t site-divider">
            <div class="flex flex-wrap gap-1.5 font-mono text-xs">
              <span class="site-tag px-2.5 py-0.5">MX</span>
              <span class="site-tag px-2.5 py-0.5">SPF</span>
              <span class="site-tag px-2.5 py-0.5">DMARC</span>
              <span class="site-tag px-2.5 py-0.5">CAA</span>
            </div>
            <span class="site-accent-text font-mono text-xs font-semibold inline-flex items-center gap-1">
              <span>Open tool</span>
              <span aria-hidden="true" class="transition-transform group-hover:translate-x-1">
                &rarr;
              </span>
            </span>
          </div>
        </.link>

        <div class="bento-card lg:col-span-4 p-6 flex flex-col justify-between gap-4">
          <div class="space-y-2.5">
            <p class="site-subtle font-mono text-xs uppercase tracking-wider">Privacy First</p>
            <h2 class="site-heading text-lg font-semibold">Zero logging, pure Erlang</h2>
            <p class="site-muted text-sm leading-relaxed">
              Every lookup runs directly from Phoenix LiveView using Erlang's
              <code class="site-tag px-1.5 py-0.5 font-mono text-xs">:inet_res</code>
              resolver. Nothing is written to disk or stored across sessions.
            </p>
          </div>

          <.link
            navigate={~p"/contact"}
            class="site-accent-text font-mono text-xs font-medium hover:underline"
          >
            Need help hardening your domain? &rarr;
          </.link>
        </div>
      </section>
    </Layouts.app>
    """
  end
end
