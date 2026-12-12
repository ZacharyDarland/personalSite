defmodule ZacharySite.Repo.Migrations.CreateContactInquiries do
  use Ecto.Migration

  def change do
    create table(:contact_inquiries) do
      add :name, :string, null: false
      add :email, :string, null: false
      add :organization, :string
      add :message, :text, null: false
      add :source, :string, null: false, default: "contact"

      timestamps(type: :utc_datetime)
    end

    create index(:contact_inquiries, [:inserted_at])
  end
end
