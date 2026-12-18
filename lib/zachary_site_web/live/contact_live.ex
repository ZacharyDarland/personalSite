defmodule ZacharySiteWeb.ContactLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Contact
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("Contact"))
     |> assign(
       :meta_description,
       "Get in touch with Zachary Darland for systems and IT consulting, self-hosting projects, or software inquiries."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/contact")
     |> assign(:status, nil)
     |> assign(:feedback, nil)
     |> assign(:form, to_form(Contact.change_inquiry(), as: :inquiry))}
  end

  @impl true
  def handle_event("send", %{"inquiry" => params}, socket) do
    honeypot = params |> Map.get("website", "") |> to_string() |> String.trim()

    if honeypot != "" do
      {:noreply,
       socket
       |> assign(:status, :ok)
       |> assign(
         :feedback,
         "Message received. I'll get back to you within a couple of business days."
       )
       |> assign(:form, to_form(Contact.change_inquiry(), as: :inquiry))}
    else
      case Contact.submit_inquiry(Map.put(params, "source", "contact")) do
        {:ok, _inquiry} ->
          {:noreply,
           socket
           |> assign(:status, :ok)
           |> assign(
             :feedback,
             "Message received. I'll follow up by email within a couple of business days."
           )
           |> assign(:form, to_form(Contact.change_inquiry(), as: :inquiry))}

        {:error, changeset} ->
          {:noreply,
           socket
           |> assign(:status, :error)
           |> assign(
             :feedback,
             "Please include your name, a valid email address, and at least a brief note."
           )
           |> assign(:form, to_form(changeset, as: :inquiry))}
      end
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/contact">
      <section class="hero-spotlight space-y-4">
        <div class="hero-ambient-orb -top-12 -left-16 size-64" aria-hidden="true" />
        <div class="relative z-10 space-y-3">
          <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
            Get in Touch
          </p>
          <h1 class="site-heading text-4xl sm:text-5xl font-semibold tracking-tight leading-[1.08]">
            Contact &amp; Consulting
          </h1>
          <p class="site-text text-base leading-relaxed max-w-2xl">
            I take on select systems and IT consulting engagements for schools and small teams
            alongside my regular day work. Reach out directly by email or use the form below.
          </p>
        </div>
      </section>

      <section class="grid gap-4 sm:grid-cols-3" data-reveal>
        <div class="bento-card p-5 sm:p-6 space-y-2.5">
          <div
            class="inline-flex items-center justify-center size-9 rounded-lg border site-divider"
            style="background-color: var(--accent-soft)"
          >
            <.icon name="hero-server-stack-micro" class="size-4 site-accent-text" />
          </div>
          <h2 class="site-heading text-base font-semibold">Linux &amp; Self-Hosting</h2>
          <p class="site-muted text-xs leading-relaxed">
            Docker Compose stacks, reverse proxies, firewalls, backups, and practical remote-access
            tooling without recurring SaaS sprawl.
          </p>
        </div>

        <div class="bento-card p-5 sm:p-6 space-y-2.5">
          <div
            class="inline-flex items-center justify-center size-9 rounded-lg border site-divider"
            style="background-color: var(--accent-soft)"
          >
            <.icon name="hero-academic-cap-micro" class="size-4 site-accent-text" />
          </div>
          <h2 class="site-heading text-base font-semibold">Small-Team &amp; K-12 IT</h2>
          <p class="site-muted text-xs leading-relaxed">
            Identity cleanup, endpoint workflows, internal tooling, and reliable documentation for
            lean IT departments.
          </p>
        </div>

        <div class="bento-card p-5 sm:p-6 space-y-2.5">
          <div
            class="inline-flex items-center justify-center size-9 rounded-lg border site-divider"
            style="background-color: var(--accent-soft)"
          >
            <.icon name="hero-shield-check-micro" class="size-4 site-accent-text" />
          </div>
          <h2 class="site-heading text-base font-semibold">DNS &amp; Email Hygiene</h2>
          <p class="site-muted text-xs leading-relaxed">
            MX migrations, SPF/DKIM/DMARC enforcement, deliverability troubleshooting, and domain
            hardening.
          </p>
        </div>
      </section>

      <section class="grid gap-6 lg:grid-cols-12" data-reveal>
        <div class="bento-card lg:col-span-8 p-6 sm:p-8 space-y-5">
          <div class="flex flex-col gap-2 sm:flex-row sm:items-baseline sm:justify-between">
            <h2 class="site-heading text-2xl font-semibold">Send a Note</h2>
            <a
              href="mailto:contact@zacharydarland.com"
              class="site-accent-text font-mono text-xs hover:underline underline-offset-4"
            >
              contact@zacharydarland.com
            </a>
          </div>

          <.form
            for={@form}
            id="contact-inquiry-form"
            phx-submit="send"
            class="space-y-4"
          >
            <div class="hidden" aria-hidden="true">
              <label for="inquiry_website">Website</label>
              <input
                id="inquiry_website"
                type="text"
                name="inquiry[website]"
                value=""
                tabindex="-1"
                autocomplete="off"
              />
            </div>

            <div class="grid gap-4 sm:grid-cols-2">
              <div class="space-y-1.5">
                <label for="inquiry_name" class="site-heading block text-xs font-medium">
                  Name
                </label>
                <input
                  id="inquiry_name"
                  type="text"
                  name={@form[:name].name}
                  value={@form[:name].value}
                  required
                  placeholder="Your name"
                  class="site-input w-full px-3.5 py-2.5 text-sm"
                />
              </div>

              <div class="space-y-1.5">
                <label for="inquiry_email" class="site-heading block text-xs font-medium">
                  Email
                </label>
                <input
                  id="inquiry_email"
                  type="email"
                  name={@form[:email].name}
                  value={@form[:email].value}
                  required
                  placeholder="you@domain.com"
                  class="site-input w-full px-3.5 py-2.5 text-sm"
                />
              </div>
            </div>

            <div class="space-y-1.5">
              <label for="inquiry_organization" class="site-heading block text-xs font-medium">
                Team or Organization <span class="site-subtle font-normal">(optional)</span>
              </label>
              <input
                id="inquiry_organization"
                type="text"
                name={@form[:organization].name}
                value={@form[:organization].value}
                placeholder="School, business, or project"
                class="site-input w-full px-3.5 py-2.5 text-sm"
              />
            </div>

            <div class="space-y-1.5">
              <label for="inquiry_message" class="site-heading block text-xs font-medium">
                How can I help?
              </label>
              <textarea
                id="inquiry_message"
                name={@form[:message].name}
                rows="5"
                required
                placeholder="A brief summary of what you're working on, timeline, or question..."
                class="site-input w-full px-3.5 py-2.5 text-sm leading-relaxed"
              >{@form[:message].value}</textarea>
            </div>

            <div class="flex flex-wrap items-center justify-between gap-3 pt-1">
              <button
                type="submit"
                phx-disable-with="Sending..."
                class="site-btn-primary cursor-pointer px-5 py-2.5 text-sm font-medium"
              >
                Send Message
              </button>
              <span class="site-subtle text-xs">
                Prefer email? Write directly to
                <a href="mailto:contact@zacharydarland.com" class="site-accent-text hover:underline">
                  contact@zacharydarland.com
                </a>
              </span>
            </div>
          </.form>

          <p
            :if={@feedback}
            role={if @status == :error, do: "alert", else: "status"}
            aria-live="polite"
            class={[
              "text-sm font-medium",
              @status == :ok && "site-accent-text",
              @status == :error && "text-red-500"
            ]}
          >
            {@feedback}
          </p>
        </div>

        <aside class="lg:col-span-4 space-y-4">
          <div class="bento-card bento-card-accent p-6 space-y-4">
            <p class="site-accent-text font-mono text-xs uppercase tracking-wider font-medium">
              Direct Line
            </p>
            <h3 class="site-heading text-xl font-semibold">Quick email copy</h3>
            <p class="site-muted text-xs leading-relaxed">
              Prefer starting a thread in your own inbox? Grab my address in one click.
            </p>
            <button
              type="button"
              data-copy-text="contact@zacharydarland.com"
              data-copy-success="Copied to clipboard!"
              class="site-btn-primary relative w-full cursor-pointer inline-flex items-center justify-center gap-2 px-4 py-2.5 text-xs font-mono font-medium"
            >
              <.icon name="hero-clipboard-document-check-micro" class="size-4" />
              <span data-copy-label>contact@zacharydarland.com</span>
            </button>
          </div>

          <div class="bento-card p-6 space-y-3 text-xs">
            <p class="site-subtle font-mono uppercase tracking-wider">Quick Links</p>
            <div class="flex flex-col gap-2 font-mono">
              <.link navigate={~p"/tools/dns-check"} class="site-accent-text hover:underline">
                Run free DNS &amp; email check &rarr;
              </.link>
              <.link navigate={~p"/projects"} class="site-muted hover:site-heading hover:underline">
                Browse active builds &rarr;
              </.link>
              <.link navigate={~p"/now"} class="site-muted hover:site-heading hover:underline">
                See current availability on /now &rarr;
              </.link>
            </div>
          </div>
        </aside>
      </section>
    </Layouts.app>
    """
  end
end
