defmodule ZacharySite.Newsletter.Subscriber do
  @moduledoc """
  Schema for Field Notes email subscribers.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "subscribers" do
    field :email, :string
    field :source, :string, default: "home"

    timestamps(type: :utc_datetime)
  end

  def changeset(subscriber, attrs) do
    subscriber
    |> cast(attrs, [:email, :source])
    |> update_change(:email, &normalize_email/1)
    |> update_change(:source, &normalize_source/1)
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/,
      message: "must be a valid email address"
    )
    |> validate_length(:email, max: 160)
    |> unique_constraint(:email)
  end

  defp normalize_email(nil), do: nil
  defp normalize_email(email), do: email |> String.trim() |> String.downcase()

  defp normalize_source(nil), do: "home"
  defp normalize_source(source), do: source |> String.trim() |> String.slice(0, 64)
end
