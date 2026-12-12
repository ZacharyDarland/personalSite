defmodule ZacharySite.Contact do
  @moduledoc """
  Handles consulting and contact inquiries persisted in Postgres and forwarded via Swoosh.
  """
  require Logger

  alias ZacharySite.Contact.Emails
  alias ZacharySite.Contact.Inquiry
  alias ZacharySite.Mailer
  alias ZacharySite.Repo
  import Ecto.Query

  def change_inquiry(attrs \\ %{}) do
    Inquiry.changeset(%Inquiry{}, attrs)
  end

  def submit_inquiry(attrs) when is_map(attrs) do
    changeset = Inquiry.changeset(%Inquiry{}, attrs)

    case Repo.insert(changeset) do
      {:ok, inquiry} ->
        deliver_notification(inquiry)
        {:ok, inquiry}

      {:error, failed_changeset} ->
        {:error, failed_changeset}
    end
  end

  def list_inquiries(repo \\ Repo) do
    from(i in Inquiry, order_by: [desc: i.inserted_at, desc: i.id])
    |> repo.all()
  end

  defp deliver_notification(inquiry) do
    case inquiry |> Emails.inquiry_notification() |> Mailer.deliver() do
      {:ok, _meta} ->
        :ok

      {:error, reason} ->
        Logger.warning(
          "Contact inquiry notification email failed for inquiry ##{inquiry.id}: #{inspect(reason)}"
        )

        :ok
    end
  end
end
