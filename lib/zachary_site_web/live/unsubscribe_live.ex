defmodule ZacharySiteWeb.UnsubscribeLive do
  use ZacharySiteWeb, :live_view

  alias ZacharySite.Newsletter
  alias ZacharySiteWeb.SEO

  @impl true
  def mount(%{"token" => token}, _session, socket) do
    subscriber = Newsletter.get_subscriber_by_token(token)

    state =
      if subscriber do
        :ready
      else
        :invalid
      end

    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("Unsubscribe"))
     |> assign(:meta_description, "Manage your email subscription on zacharydarland.com.")
     |> assign(:token, token)
     |> assign(:subscriber, subscriber)
     |> assign(:state, state)}
  end

  @impl true
  def handle_event("confirm_unsubscribe", _params, socket) do
    case Newsletter.unsubscribe_by_token(socket.assigns.token) do
      {:ok, _deleted} ->
        {:noreply, assign(socket, state: :unsubscribed, subscriber: nil)}

      {:error, :not_found} ->
        {:noreply, assign(socket, state: :invalid, subscriber: nil)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/unsubscribe" container={:narrow}>
      <section class="site-card max-w-xl p-6 sm:p-8 space-y-4">
        <%= case @state do %>
          <% :ready -> %>
            <h1 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight">
              Unsubscribe from updates
            </h1>
            <p class="site-text text-sm leading-relaxed">
              Click below to remove
              <strong class="site-heading font-mono">{@subscriber.email}</strong>
              from the zacharydarland.com mailing list.
            </p>
            <div class="flex flex-wrap items-center gap-3 pt-1">
              <button
                type="button"
                id="confirm-unsubscribe-btn"
                phx-click="confirm_unsubscribe"
                class="site-btn-primary cursor-pointer px-4 py-2 text-sm font-medium"
              >
                Confirm Unsubscribe
              </button>
              <.link navigate={~p"/"} class="site-btn-secondary px-4 py-2 text-sm font-medium">
                Keep Subscription
              </.link>
            </div>
          <% :unsubscribed -> %>
            <h1 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight">
              You've been unsubscribed
            </h1>
            <p role="status" aria-live="polite" class="site-text text-sm leading-relaxed">
              Your email address has been removed from the mailing list. You won't receive any
              further updates.
            </p>
            <div class="pt-1">
              <.link
                navigate={~p"/"}
                class="site-btn-secondary inline-block px-4 py-2 text-sm font-medium"
              >
                Back to Home &rarr;
              </.link>
            </div>
          <% :invalid -> %>
            <h1 class="site-heading text-2xl sm:text-3xl font-semibold tracking-tight">
              Unsubscribe link unavailable
            </h1>
            <p class="site-muted text-sm leading-relaxed">
              This unsubscribe link has already been used or is no longer valid. If you still need
              help, reach out at <a
                href="mailto:contact@zacharydarland.com"
                class="site-accent-text hover:underline"
              >
                contact@zacharydarland.com
              </a>.
            </p>
            <div class="pt-1">
              <.link
                navigate={~p"/"}
                class="site-btn-secondary inline-block px-4 py-2 text-sm font-medium"
              >
                Back to Home &rarr;
              </.link>
            </div>
        <% end %>
      </section>
    </Layouts.app>
    """
  end
end
