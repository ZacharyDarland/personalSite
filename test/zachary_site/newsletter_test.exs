defmodule ZacharySite.NewsletterTest do
  use ZacharySite.DataCase, async: true

  alias ZacharySite.Newsletter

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
end
