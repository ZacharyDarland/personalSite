defmodule ZacharySiteWeb.NewsletterBox do
  @moduledoc """
  Shared email newsletter signup LiveComponent backed by Postgres with honeypot protection.
  """
  use ZacharySiteWeb, :live_component

  alias ZacharySite.Newsletter

  @confirm_message "You're subscribed. Look out for updates about once per month or when there's something big worth sharing."

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:source, fn -> "home" end)
     |> assign_new(:status, fn -> nil end)
     |> assign_new(:message, fn -> nil end)
     |> assign_new(:form, fn -> to_form(Newsletter.change_subscriber(), as: :subscriber) end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <section
      id={@id}
      class="bento-card bento-card-accent p-6 sm:p-8"
      aria-label="Email Newsletter"
    >
      <div
        class="bento-dot-pattern bento-mask-radial pointer-events-none absolute inset-0 opacity-60"
        aria-hidden="true"
      />
      <div class="relative z-10 flex flex-col gap-5 lg:flex-row lg:items-center lg:justify-between">
        <div class="space-y-2 max-w-xl">
          <p class="site-accent-text inline-flex items-center gap-2 font-mono text-[11px] uppercase tracking-wider font-medium">
            <span class="live-pulse-dot" aria-hidden="true" />
            <span>Field Notes</span>
          </p>
          <h2 class="site-heading text-2xl font-semibold tracking-tight">
            Follow along by email
          </h2>
          <p class="site-muted text-sm leading-relaxed">
            Build logs, self-hosting notes, and lessons from shipping small software. No fluff,
            unsubscribe anytime.
          </p>
        </div>

        <.form
          for={@form}
          id={"#{@id}-form"}
          phx-target={@myself}
          phx-submit="subscribe"
          class="flex w-full lg:w-auto flex-col sm:flex-row gap-2.5"
        >
          <div class="hidden" aria-hidden="true">
            <input
              type="text"
              name="subscriber[website]"
              value=""
              tabindex="-1"
              autocomplete="off"
            />
          </div>
          <input
            type="email"
            name={@form[:email].name}
            value={@form[:email].value}
            required
            placeholder="you@domain.com"
            aria-label="Email address"
            class="site-input w-full sm:w-72 lg:w-80 px-3.5 py-2.5 text-sm"
          />
          <button
            type="submit"
            class="site-btn-primary cursor-pointer px-5 py-2.5 text-sm font-medium whitespace-nowrap"
          >
            Subscribe
          </button>
        </.form>
      </div>

      <p
        :if={@message}
        role={if @status == :error, do: "alert", else: "status"}
        aria-live="polite"
        class={[
          "relative z-10 mt-4 text-xs font-medium",
          @status == :ok && "site-accent-text",
          @status == :error && "text-red-500"
        ]}
      >
        {@message}
      </p>
    </section>
    """
  end

  @impl true
  def handle_event("subscribe", %{"subscriber" => params}, socket) do
    honeypot = params |> Map.get("website", "") |> to_string() |> String.trim()
    email = Map.get(params, "email", "")

    if honeypot != "" do
      {:noreply,
       socket
       |> assign(:status, :ok)
       |> assign(:message, @confirm_message)
       |> assign(:form, to_form(Newsletter.change_subscriber(), as: :subscriber))}
    else
      case Newsletter.subscribe(email, socket.assigns.source) do
        {:ok, :already_subscribed} ->
          {:noreply,
           socket
           |> assign(:status, :ok)
           |> assign(:message, "You are already on the list.")
           |> assign(:form, to_form(Newsletter.change_subscriber(), as: :subscriber))}

        {:ok, _subscriber} ->
          {:noreply,
           socket
           |> assign(:status, :ok)
           |> assign(:message, @confirm_message)
           |> assign(:form, to_form(Newsletter.change_subscriber(), as: :subscriber))}

        {:error, changeset} ->
          {:noreply,
           socket
           |> assign(:status, :error)
           |> assign(:message, "Please enter a valid email address.")
           |> assign(:form, to_form(changeset, as: :subscriber))}
      end
    end
  end
end
