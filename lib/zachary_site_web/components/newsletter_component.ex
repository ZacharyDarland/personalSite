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
      class="rounded-lg border border-slate-200 bg-white/80 p-6 shadow-xs"
      aria-label="Field Notes Newsletter"
    >
      <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div class="space-y-1">
          <p class="font-mono text-xs uppercase tracking-wider text-[#15803D]">
            Newsletter · Field Notes
          </p>
          <h2 class="text-base font-semibold text-slate-900">
            One calm email a month. Zero hype.
          </h2>
          <p class="text-sm text-slate-600">
            New DevOps, security, and school-IT tutorials plus honest numbers from my 2-week builds.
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
            class="w-full sm:w-64 rounded-md border border-slate-300 bg-[#FAF9F6] px-3 py-2 text-sm text-slate-900 placeholder:text-slate-400 focus:border-[#15803D] focus:outline-none"
          />
          <button
            type="submit"
            class="cursor-pointer rounded-md bg-[#15803D] px-4 py-2 text-sm font-medium text-white hover:bg-[#166534] transition-colors whitespace-nowrap"
          >
            Subscribe
          </button>
        </.form>
      </div>

      <p
        :if={@message}
        class={[
          "mt-3 text-xs font-medium",
          @status == :ok && "text-[#15803D]",
          @status == :error && "text-red-700"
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
