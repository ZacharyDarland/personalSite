defmodule ZacharySite.NewsletterTest do
  use ZacharySite.DataCase, async: true

  alias ZacharySite.Newsletter
  alias ZacharySite.Newsletter.Subscriber

  test "subscribes valid normalized email and handles duplicates gracefully" do
    assert {:ok, subscriber} = Newsletter.subscribe("  Zack@Example.COM ", "home")
    assert subscriber.email == "zack@example.com"
    assert subscriber.source == "home"
    assert Newsletter.subscriber_count() == 1

    assert {:ok, :already_subscribed} = Newsletter.subscribe("zack@example.com", "post:test")
    assert Newsletter.subscriber_count() == 1
  end

  test "rejects invalid email addresses" do
    assert {:error, changeset} = Newsletter.subscribe("not-an-email", "home")
    assert %{email: ["must be a valid email address"]} = errors_on(changeset)
  end

  test "lists subscribers ordered chronologically by signup time and id" do
    t1 = ~U[2026-11-01 10:00:00Z]
    t2 = ~U[2026-11-02 10:00:00Z]

    Repo.insert!(%Subscriber{
      email: "later@example.com",
      source: "home",
      inserted_at: t2,
      updated_at: t2
    })

    Repo.insert!(%Subscriber{
      email: "earlier-a@example.com",
      source: "post:a",
      inserted_at: t1,
      updated_at: t1
    })

    Repo.insert!(%Subscriber{
      email: "earlier-b@example.com",
      source: "post:b",
      inserted_at: t1,
      updated_at: t1
    })

    emails = Newsletter.list_subscribers() |> Enum.map(& &1.email)
    assert emails == ["earlier-a@example.com", "earlier-b@example.com", "later@example.com"]
  end

  test "formats subscribers as plain emails or CSV with proper escaping" do
    assert Newsletter.format_subscribers([], :emails) == ""
    assert Newsletter.format_subscribers([], :csv) == "email,source,inserted_at\n"

    t1 = ~U[2026-12-01 12:30:00Z]
    t2 = ~U[2026-12-02 08:15:00Z]

    subscribers = [
      %Subscriber{email: "alice@example.com", source: "home", inserted_at: t1},
      %Subscriber{email: "bob@example.com", source: ~s(blog, "notes"), inserted_at: t2}
    ]

    assert Newsletter.format_subscribers(subscribers, :emails) ==
             "alice@example.com\nbob@example.com\n"

    assert Newsletter.format_subscribers(subscribers, :csv) ==
             """
             email,source,inserted_at
             alice@example.com,home,2026-12-01T12:30:00Z
             bob@example.com,"blog, ""notes\""",2026-12-02T08:15:00Z
             """
  end
end
