defmodule ZacharySite.Newsletter.Emails do
  @moduledoc """
  Transactional Swoosh emails for newsletter subscriptions.
  """
  import Swoosh.Email

  alias ZacharySite.Newsletter.Subscriber

  @from {"Zachary Darland", "contact@zacharydarland.com"}
  @base_url "https://zacharydarland.com"

  def welcome_email(%Subscriber{} = subscriber) do
    unsubscribe_url = "#{@base_url}/unsubscribe/#{subscriber.unsubscribe_token}"

    new()
    |> to(subscriber.email)
    |> from(@from)
    |> reply_to(@from)
    |> subject("You're on the list — Zachary Darland")
    |> text_body("""
    Thanks for subscribing to updates from zacharydarland.com.

    I send occasional build logs, self-hosting notes, and writeups on small software projects—roughly once a month or whenever there's something genuinely worth sharing.

    No spam, and you can unsubscribe with one click at any time:
    #{unsubscribe_url}

    — Zachary
    #{@base_url}
    """)
    |> html_body("""
    <p>Thanks for subscribing to updates from <a href="#{@base_url}">zacharydarland.com</a>.</p>
    <p>I send occasional build logs, self-hosting notes, and writeups on small software projects—roughly once a month or whenever there's something genuinely worth sharing.</p>
    <p style="font-size: 13px; color: #64748b;">
      No spam. <a href="#{unsubscribe_url}">Unsubscribe with one click</a> at any time.
    </p>
    <p>— Zachary</p>
    """)
  end
end
