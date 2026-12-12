defmodule ZacharySite.Newsletter.Subscriber do
  @moduledoc """
  Schema for Field Notes email subscribers.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "subscribers" do
    field :email, :string
    field :source, :string, default: "home"
    field :unsubscribe_token, :string

    timestamps(type: :utc_datetime)
  end

  def changeset(subscriber, attrs) do
    subscriber
    |> cast(attrs, [:email, :source])
    |> update_change(:email, &normalize_email/1)
    |> update_change(:source, &normalize_source/1)
    |> put_unsubscribe_token()
    |> validate_required([:email, :unsubscribe_token])
    |> validate_format(:email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/,
      message: "must be a valid email address"
    )
    |> validate_length(:email, max: 160)
    |> unique_constraint(:email)
    |> unique_constraint(:unsubscribe_token)
  end

  defp normalize_email(nil), do: nil
  defp normalize_email(email), do: email |> String.trim() |> String.downcase()

  defp normalize_source(nil), do: "home"
  defp normalize_source(source), do: source |> String.trim() |> String.slice(0, 64)

  def generate_token do
    :crypto.strong_rand_bytes(24) |> Base.url_encode64(padding: false)
  end

  defp put_unsubscribe_token(changeset) do
    case get_field(changeset, :unsubscribe_token) do
      token when is_binary(token) and byte_size(token) > 0 -> changeset
      _ -> put_change(changeset, :unsubscribe_token, generate_token())
    end
  end
end
