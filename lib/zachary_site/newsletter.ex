defmodule ZacharySite.Newsletter do
  @moduledoc """
  Handles Field Notes newsletter signups persisted in Postgres.
  """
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
        {:ok, subscriber}

      {:error, %Ecto.Changeset{errors: errors} = failed_changeset} ->
        if Keyword.has_key?(errors, :email) && unique_email_error?(errors) do
          {:ok, :already_subscribed}
        else
          {:error, failed_changeset}
        end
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
