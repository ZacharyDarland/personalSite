defmodule ZacharySite.Newsletter do
  @moduledoc """
  Handles Field Notes newsletter signups persisted in Postgres.
  """
  alias ZacharySite.Newsletter.Subscriber
  alias ZacharySite.Repo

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

  defp unique_email_error?(errors) do
    Enum.any?(errors, fn
      {:email, {_msg, opts}} -> Keyword.get(opts, :constraint) == :unique
      _ -> false
    end)
  end
end
