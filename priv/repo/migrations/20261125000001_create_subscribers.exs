defmodule ZacharySite.Repo.Migrations.CreateSubscribers do
  use Ecto.Migration

  def change do
    create table(:subscribers) do
      add :email, :string, null: false
      add :source, :string, null: false, default: "home"

      timestamps(type: :utc_datetime)
    end

    create unique_index(:subscribers, [:email])
  end
end
