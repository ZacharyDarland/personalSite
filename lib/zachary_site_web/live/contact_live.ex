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
      <section class="space-y-3">
        <h1 class="site-heading text-3xl sm:text-4xl font-semibold tracking-tight">
          Contact &amp; Consulting
        </h1>
        <p class="site-text text-sm sm:text-base leading-relaxed max-w-2xl">
          I take on select systems and IT consulting engagements for schools and small teams
          alongside my regular day work. Reach out directly by email or use the form below.
        </p>
      </section>

      <section class="grid gap-4 sm:grid-cols-3">
        <div class="site-card p-5 space-y-1.5">
          <h2 class="site-heading text-base font-semibold">Linux &amp; Self-Hosting</h2>
          <p class="site-muted text-xs leading-relaxed">
            Docker Compose stacks, reverse proxies, firewalls, backups, and practical remote-access
            tooling without recurring SaaS sprawl.
          </p>
        </div>

        <div class="site-card p-5 space-y-1.5">
          <h2 class="site-heading text-base font-semibold">Small-Team &amp; K-12 IT</h2>
          <p class="site-muted text-xs leading-relaxed">
            Identity cleanup, endpoint workflows, internal tooling, and reliable documentation for
            lean IT departments.
          </p>
        </div>

        <div class="site-card p-5 space-y-1.5">
          <h2 class="site-heading text-base font-semibold">DNS &amp; Email Hygiene</h2>
          <p class="site-muted text-xs leading-relaxed">
            MX migrations, SPF/DKIM/DMARC enforcement, deliverability troubleshooting, and domain
            hardening.
          </p>
        </div>
      </section>

      <section class="site-card p-6 space-y-5">
        <div class="flex flex-col gap-2 sm:flex-row sm:items-baseline sm:justify-between">
          <h2 class="site-heading text-xl font-semibold">Send a Note</h2>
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
                class="site-input w-full px-3 py-2 text-sm"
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
                class="site-input w-full px-3 py-2 text-sm"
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
              class="site-input w-full px-3 py-2 text-sm"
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
              class="site-input w-full px-3 py-2 text-sm leading-relaxed"
            >{@form[:message].value}</textarea>
          </div>

          <div class="flex flex-wrap items-center justify-between gap-3 pt-1">
            <button
              type="submit"
              class="site-btn-primary cursor-pointer px-5 py-2 text-sm font-medium"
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
      </section>
    </Layouts.app>
    """
  end
end
