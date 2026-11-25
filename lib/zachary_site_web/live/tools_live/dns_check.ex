defmodule ZacharySiteWeb.ToolsLive.DnsCheck do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Tools.DnsChecker

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "DNS & Email Hygiene Checker")
     |> assign(
       :meta_description,
       "Free zero-login MX, SPF, DMARC, and CAA checker built with Phoenix LiveView and Erlang :inet_res."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/tools/dns-check")
     |> assign(:domain_input, "")
     |> assign(:error, nil)
     |> assign(:report, nil)}
  end

  @impl true
  def handle_event("check", %{"domain" => domain}, socket) do
    run_lookup(socket, domain)
  end

  def handle_event("sample", %{"domain" => domain}, socket) do
    run_lookup(socket, domain)
  end

  defp run_lookup(socket, domain) do
    case DnsChecker.check(domain) do
      {:ok, report} ->
        {:noreply,
         socket
         |> assign(:domain_input, report.domain)
         |> assign(:error, nil)
         |> assign(:report, report)}

      {:error, reason} ->
        {:noreply,
         socket
         |> assign(:domain_input, domain)
         |> assign(:error, reason)
         |> assign(:report, nil)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/tools">
      <section class="space-y-3">
        <.link
          navigate={~p"/tools"}
          class="inline-block font-mono text-xs text-slate-500 hover:text-slate-900"
        >
          &larr; All Tools
        </.link>
        <h1 class="text-2xl sm:text-3xl font-bold tracking-tight text-slate-900">
          DNS &amp; Email Hygiene Checker
        </h1>
        <p class="text-sm sm:text-base text-slate-600 max-w-2xl">
          Quick live lookup for <strong>MX</strong>, <strong>SPF</strong>, <strong>DMARC</strong>,
          and <strong>CAA</strong> records using Erlang's built-in resolver. Nothing is logged or
          stored.
        </p>

        <form id="dns-check-form" phx-submit="check" class="flex flex-col sm:flex-row gap-2 pt-2">
          <input
            type="text"
            name="domain"
            value={@domain_input}
            placeholder="example.com"
            aria-label="Domain name"
            class="flex-1 rounded-md border border-slate-300 bg-white px-3.5 py-2.5 font-mono text-sm text-slate-900 placeholder:text-slate-400 focus:border-[#15803D] focus:outline-none"
          />
          <button
            type="submit"
            class="cursor-pointer rounded-md bg-[#15803D] px-5 py-2.5 text-sm font-medium text-white hover:bg-[#166534] transition-colors"
          >
            Check Domain
          </button>
        </form>

        <div class="flex flex-wrap items-center gap-2 text-xs text-slate-500 font-mono">
          <span>Quick samples:</span>
          <button
            :for={sample <- ~w(zacharydarland.com elixir-lang.org google.com)}
            type="button"
            phx-click="sample"
            phx-value-domain={sample}
            class="cursor-pointer rounded border border-slate-300 bg-white px-2 py-0.5 hover:border-slate-500 text-slate-700"
          >
            {sample}
          </button>
        </div>

        <p :if={@error} class="text-sm font-medium text-red-700">{@error}</p>
      </section>

      <section :if={@report} class="space-y-4">
        <div class="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-slate-200 bg-white p-4">
          <div>
            <p class="font-mono text-xs text-slate-500">Inspected Domain</p>
            <p class="font-mono text-lg font-semibold text-slate-900">{@report.domain}</p>
          </div>
          <.status_badge status={@report.overall_status} />
        </div>

        <div class="space-y-3">
          <article
            :for={check <- @report.checks}
            class="rounded-lg border border-slate-200 bg-white/90 p-5 space-y-2.5"
          >
            <div class="flex items-center justify-between gap-2">
              <h2 class="text-base font-semibold text-slate-900">{check.label}</h2>
              <.status_badge status={check.status} />
            </div>

            <p class="text-sm text-slate-700">{check.summary}</p>

            <div
              :if={check.records != []}
              class="rounded bg-slate-900 p-3 font-mono text-xs text-slate-100 overflow-x-auto space-y-1"
            >
              <div :for={record <- check.records}>{record}</div>
            </div>

            <p class="text-xs leading-relaxed text-slate-600">
              <span class="font-semibold text-slate-800">Note:</span>
              {check.hint}
            </p>
          </article>
        </div>
      </section>
    </Layouts.app>
    """
  end

  attr :status, :atom, required: true

  defp status_badge(assigns) do
    ~H"""
    <span class={[
      "rounded-full px-2.5 py-0.5 font-mono text-xs font-medium border",
      @status == :pass && "bg-emerald-50 text-[#15803D] border-emerald-200",
      @status == :warn && "bg-amber-50 text-amber-800 border-amber-200",
      @status == :missing && "bg-red-50 text-red-700 border-red-200"
    ]}>
      {status_label(@status)}
    </span>
    """
  end

  defp status_label(:pass), do: "PASS"
  defp status_label(:warn), do: "WARN"
  defp status_label(:missing), do: "MISSING"
end
