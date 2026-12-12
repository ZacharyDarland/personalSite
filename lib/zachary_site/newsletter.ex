defmodule ZacharySite.Newsletter do
  @moduledoc """
  Handles Field Notes newsletter signups persisted in Postgres.
  """
  require Logger

  alias ZacharySite.Mailer
  alias ZacharySite.Newsletter.Emails
  alias ZacharySite.Newsletter.Subscriber
  alias ZacharySite.Repo
  import Ecto.Query

  def change_subscriber(attrs \\ %{}) do
    Subscriber.changeset(%Subscriber{}, attrs)
  end

  def subscribe(email, source \\ "home") when is_binary(email) do
    changeset = Subscriber.changeset(%Subscriber{}, %{email: email, source: source})

    case Repo.insert(changeset) do
      {:ok, subscriber} ->
        deliver_welcome_email(subscriber)
        {:ok, subscriber}

      {:error, %Ecto.Changeset{errors: errors} = failed_changeset} ->
        if Keyword.has_key?(errors, :email) && unique_email_error?(errors) do
          {:ok, :already_subscribed}
        else
          {:error, failed_changeset}
        end
    end
  end

  @doc """
  Looks up a subscriber by their one-click unsubscribe token without deleting.
  """
  def get_subscriber_by_token(token) when is_binary(token) do
    trimmed = String.trim(token)
    if trimmed == "", do: nil, else: Repo.get_by(Subscriber, unsubscribe_token: trimmed)
  end

  def get_subscriber_by_token(_), do: nil

  @doc """
  Unsubscribes a reader using their one-click unsubscribe token.
  """
  def unsubscribe_by_token(token) when is_binary(token) do
    trimmed = String.trim(token)

    if trimmed == "" do
      {:error, :not_found}
    else
      case Repo.get_by(Subscriber, unsubscribe_token: trimmed) do
        nil -> {:error, :not_found}
        subscriber -> Repo.delete(subscriber)
      end
    end
  end

  def unsubscribe_by_token(_), do: {:error, :not_found}

  defp deliver_welcome_email(subscriber) do
    case subscriber |> Emails.welcome_email() |> Mailer.deliver() do
      {:ok, _meta} ->
        :ok

      {:error, reason} ->
        Logger.warning(
          "Newsletter welcome email failed for #{subscriber.email}: #{inspect(reason)}"
        )

        :ok
    end
  end

  def subscriber_count do
    Repo.aggregate(Subscriber, :count, :id)
  end

  @doc """
  Lists subscribers ordered chronologically by signup time.
  """
  def list_subscribers(repo \\ Repo) do
    from(s in Subscriber, order_by: [asc: s.inserted_at, asc: s.id])
    |> repo.all()
  end

  @doc """
  Formats subscribers as newline-delimited `:emails` or RFC 4180 `:csv`.
  """
  def format_subscribers(subscribers, format \\ :emails)

  def format_subscribers([], :emails), do: ""

  def format_subscribers(subscribers, :emails) do
    Enum.map_join(subscribers, "\n", & &1.email) <> "\n"
  end

  def format_subscribers(subscribers, :csv) do
    header = "email,source,inserted_at"

    rows =
      Enum.map(subscribers, fn subscriber ->
        [subscriber.email, subscriber.source, subscriber.inserted_at]
        |> Enum.map_join(",", &csv_escape/1)
      end)

    Enum.join([header | rows], "\n") <> "\n"
  end

  defp csv_escape(nil), do: ""
  defp csv_escape(%DateTime{} = dt), do: DateTime.to_iso8601(dt)

  defp csv_escape(value) when is_binary(value) do
    if String.contains?(value, [",", "\"", "\n", "\r"]) do
      escaped = String.replace(value, "\"", "\"\"")
      ~s("#{escaped}")
    else
      value
    end
  end

  defp unique_email_error?(errors) do
    Enum.any?(errors, fn
      {:email, {_msg, opts}} -> Keyword.get(opts, :constraint) == :unique
      _ -> false
    end)
  end
end
