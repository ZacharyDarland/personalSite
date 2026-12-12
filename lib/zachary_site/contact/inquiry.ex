defmodule ZacharySite.Contact.Inquiry do
  @moduledoc """
  Schema for consulting and contact inquiries submitted through /contact.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "contact_inquiries" do
    field :name, :string
    field :email, :string
    field :organization, :string
    field :message, :string
    field :source, :string, default: "contact"

    timestamps(type: :utc_datetime)
  end

  def changeset(inquiry, attrs) do
    inquiry
    |> cast(attrs, [:name, :email, :organization, :message, :source])
    |> update_change(:name, &trim_or_nil/1)
    |> update_change(:email, &normalize_email/1)
    |> update_change(:organization, &trim_or_nil/1)
    |> update_change(:message, &trim_or_nil/1)
    |> update_change(:source, &normalize_source/1)
    |> validate_required([:name, :email, :message])
    |> validate_length(:name, min: 2, max: 120)
    |> validate_format(:email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/,
      message: "must be a valid email address"
    )
    |> validate_length(:email, max: 160)
    |> validate_length(:organization, max: 160)
    |> validate_length(:message, min: 10, max: 4000)
  end

  defp trim_or_nil(nil), do: nil

  defp trim_or_nil(value) when is_binary(value) do
    case String.trim(value) do
      "" -> nil
      trimmed -> trimmed
    end
  end

  defp normalize_email(nil), do: nil
  defp normalize_email(email), do: email |> String.trim() |> String.downcase()

  defp normalize_source(nil), do: "contact"
  defp normalize_source(source), do: source |> String.trim() |> String.slice(0, 64)
end
