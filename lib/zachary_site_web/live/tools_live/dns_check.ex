defmodule ZacharySiteWeb.ToolsLive.DnsCheck do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Tools.DnsChecker
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("DNS & Email Hygiene Checker"))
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
      <section class="bento-card p-6 sm:p-8 space-y-5">
        <div
          class="bento-grid-pattern bento-mask-radial pointer-events-none absolute inset-0 opacity-50"
          aria-hidden="true"
        />
        <div class="relative z-10 space-y-4">
          <.link
            navigate={~p"/tools"}
            class="site-subtle hover:site-accent-text inline-block font-mono text-xs hover:underline underline-offset-4 transition-colors"
          >
            &larr; All Tools
          </.link>
          <h1 class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight">
            DNS &amp; Email Hygiene Checker
          </h1>
          <p class="site-muted text-sm sm:text-base max-w-2xl leading-relaxed">
            Quick live lookup for <strong>MX</strong>, <strong>SPF</strong>, <strong>DMARC</strong>,
            and <strong>CAA</strong> records using Erlang's built-in resolver. Nothing is logged or
            stored.
          </p>

          <form
            id="dns-check-form"
            phx-submit="check"
            class="flex flex-col sm:flex-row gap-2.5 pt-2 max-w-3xl"
          >
            <input
              type="text"
              name="domain"
              value={@domain_input}
              placeholder="example.com"
              aria-label="Domain name"
              class="site-input flex-1 px-4 py-2.5 font-mono text-sm"
            />
            <button
              type="submit"
              phx-disable-with="Checking..."
              class="site-btn-primary cursor-pointer px-6 py-2.5 text-sm font-medium whitespace-nowrap"
            >
              Check Domain
            </button>
          </form>

          <div class="site-subtle flex flex-wrap items-center gap-2 text-xs font-mono">
            <span>Quick samples:</span>
            <button
              :for={sample <- ~w(zacharydarland.com elixir-lang.org google.com)}
              type="button"
              phx-click="sample"
              phx-value-domain={sample}
              class="site-pill cursor-pointer px-2.5 py-1"
            >
              {sample}
            </button>
          </div>

          <p :if={@error} role="alert" class="text-sm font-medium text-red-500">{@error}</p>
        </div>
      </section>

      <section :if={@report} aria-live="polite" class="space-y-5">
        <% pass_count = Enum.count(@report.checks, &(&1.status == :pass)) %>
        <% total_checks = max(1, length(@report.checks)) %>
        <% pass_pct = round(pass_count / total_checks * 100) %>

        <div class="bento-card p-5 sm:p-6 space-y-4">
          <div class="flex flex-wrap items-center justify-between gap-3">
            <div>
              <p class="site-subtle font-mono text-xs">Inspected Domain</p>
              <p class="site-heading font-mono text-xl font-semibold">{@report.domain}</p>
            </div>
            <div class="flex items-center gap-3">
              <span class="site-subtle font-mono text-xs">
                {pass_count}/{length(@report.checks)} checks passing
              </span>
              <.status_badge status={@report.overall_status} />
            </div>
          </div>

          <div
            class="h-2 w-full rounded-full overflow-hidden border site-divider"
            style="background-color: var(--bg-tag)"
          >
            <div
              class="h-full transition-all duration-300"
              style={"width: #{pass_pct}%; background-color: var(--accent)"}
            />
          </div>
        </div>

        <div class="grid gap-4 lg:gap-5 xl:gap-6 md:grid-cols-2">
          <article
            :for={check <- @report.checks}
            class="bento-card p-5 sm:p-6 flex flex-col justify-between gap-4"
          >
            <div class="space-y-3">
              <div class="flex items-center justify-between gap-2">
                <h2 class="site-heading text-lg font-semibold">{check.label}</h2>
                <.status_badge status={check.status} />
              </div>

              <p class="site-text text-sm leading-relaxed">
                <.inline_code_text text={check.summary} />
              </p>

              <div
                :if={check.records != []}
                class="site-code-box p-3 font-mono text-xs overflow-x-auto space-y-1.5"
              >
                <div :for={record <- check.records} class="break-all">{record}</div>
              </div>
            </div>

            <div class="site-divider border-t pt-3 flex items-start justify-between gap-3">
              <p class="site-muted text-xs leading-relaxed">
                <span class="site-heading font-semibold">Note:</span>
                <.inline_code_text text={check.hint} />
              </p>

              <button
                :if={check.records != []}
                type="button"
                data-copy-text={Enum.join(check.records, "\n")}
                data-copy-success="Copied"
                class="site-pill relative cursor-pointer px-2 py-0.5 font-mono text-[10px] shrink-0"
              >
                <span data-copy-label>Copy</span>
              </button>
            </div>
          </article>
        </div>
      </section>
    </Layouts.app>
    """
  end

  attr :text, :string, required: true

  defp inline_code_text(assigns) do
    segments = parse_inline_code(assigns.text)
    assigns = assign(assigns, :segments, segments)

    ~H"""
    <%= for segment <- @segments do %>
      <%= case segment do %>
        <% {:code, code} -> %>
          <code class="site-tag px-1.5 py-0.5 font-mono text-[0.88em]">{code}</code>
        <% {:text, text} -> %>
          {text}
      <% end %>
    <% end %>
    """
  end

  defp parse_inline_code(text) when is_binary(text) do
    ~r/`([^`]+)`/
    |> Regex.split(text, include_captures: true, trim: true)
    |> Enum.map(fn part ->
      if String.starts_with?(part, "`") and String.ends_with?(part, "`") and byte_size(part) >= 2 do
        {:code, String.slice(part, 1..-2//1)}
      else
        {:text, part}
      end
    end)
  end

  attr :status, :atom, required: true

  defp status_badge(assigns) do
    ~H"""
    <span class={[
      "rounded-full px-2.5 py-0.5 font-mono text-xs font-medium",
      @status == :pass && "site-badge-live",
      @status == :warn && "site-badge-progress",
      @status == :missing && "site-badge-missing"
    ]}>
      {status_label(@status)}
    </span>
    """
  end

  defp status_label(:pass), do: "PASS"
  defp status_label(:warn), do: "WARN"
  defp status_label(:missing), do: "MISSING"
end
