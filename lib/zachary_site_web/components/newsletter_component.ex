defmodule ZacharySiteWeb.NewsletterBox do
  @moduledoc """
  Shared Field Notes newsletter signup LiveComponent backed by Postgres.
  """
  use ZacharySiteWeb, :live_component

  alias ZacharySite.Newsletter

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
      class="site-card p-6"
      aria-label="Field Notes Newsletter"
    >
      <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div class="space-y-1">
          <p class="site-accent-text font-mono text-xs uppercase tracking-wider">
            Newsletter · Field Notes
          </p>
          <h2 class="site-heading text-base font-semibold">
            Hear more from me
          </h2>
          <p class="site-muted text-sm">
            Thoughts, status updates and tech tutorials
          </p>
        </div>

        <.form
          for={@form}
          id={"#{@id}-form"}
          phx-target={@myself}
          phx-submit="subscribe"
          class="flex w-full sm:w-auto flex-col sm:flex-row gap-2"
        >
          <input
            type="email"
            name={@form[:email].name}
            value={@form[:email].value}
            required
            placeholder="you@domain.com"
            aria-label="Email address"
            class="site-input w-full sm:w-64 px-3 py-2 text-sm"
          />
          <button
            type="submit"
            class="site-btn-primary cursor-pointer px-4 py-2 text-sm font-medium whitespace-nowrap"
          >
            Subscribe
          </button>
        </.form>
      </div>

      <p
        :if={@message}
        class={[
          "mt-3 text-xs font-medium",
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
  def handle_event("subscribe", %{"subscriber" => %{"email" => email}}, socket) do
    case Newsletter.subscribe(email, socket.assigns.source) do
      {:ok, :already_subscribed} ->
        {:noreply,
         socket
         |> assign(:status, :ok)
         |> assign(:message, "You are already on the Field Notes list.")
         |> assign(:form, to_form(Newsletter.change_subscriber(), as: :subscriber))}

      {:ok, _subscriber} ->
        {:noreply,
         socket
         |> assign(:status, :ok)
         |> assign(:message, "Subscribed. Talk to you in next month's Field Notes.")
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
