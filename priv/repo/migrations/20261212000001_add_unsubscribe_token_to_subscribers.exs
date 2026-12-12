defmodule ZacharySite.Repo.Migrations.AddUnsubscribeTokenToSubscribers do
  use Ecto.Migration

  def up do
    alter table(:subscribers) do
      add :unsubscribe_token, :string
    end

    execute """
    UPDATE subscribers
    SET unsubscribe_token = replace(gen_random_uuid()::text, '-', '')
    WHERE unsubscribe_token IS NULL
    """

    alter table(:subscribers) do
      modify :unsubscribe_token, :string, null: false
    end

    create unique_index(:subscribers, [:unsubscribe_token])
  end

  def down do
    drop unique_index(:subscribers, [:unsubscribe_token])

    alter table(:subscribers) do
      remove :unsubscribe_token
    end
  end
end
