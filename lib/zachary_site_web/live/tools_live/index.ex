defmodule ZacharySiteWeb.ToolsLive.Index do
  use ZacharySiteWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Tools")
     |> assign(
       :meta_description,
       "Free, zero-login LiveView utilities for sysadmins, small IT teams, and builders."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/tools")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/tools">
      <section class="space-y-3">
        <h1 class="text-2xl sm:text-3xl font-bold tracking-tight text-slate-900">
          Free Sysadmin &amp; Ops Tools
        </h1>
        <p class="text-sm sm:text-base text-slate-600 max-w-2xl">
          Small online utilities built for a variety of occasions.
        </p>
      </section>

      <section class="grid gap-4 sm:grid-cols-2">
        <.link
          navigate={~p"/tools/dns-check"}
          class="group rounded-lg border border-slate-200 bg-white/80 p-5 hover:border-slate-400 transition-colors space-y-2"
        >
          <div class="flex items-center justify-between">
            <span class="font-mono text-xs text-[#15803D]">LIVE · ZERO LOGIN</span>
            <span class="font-mono text-xs text-slate-400">/tools/dns-check</span>
          </div>
          <h2 class="text-lg font-semibold text-slate-900 group-hover:text-[#15803D] transition-colors">
            DNS &amp; Email Hygiene Checker
          </h2>
          <p class="text-sm text-slate-600">
            Inspect MX, SPF, DMARC, and CAA records for any domain in real time with plain-English
            remediation notes.
          </p>
        </.link>
      </section>
    </Layouts.app>
    """
  end
end
