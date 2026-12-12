defmodule ZacharySite.Contact.Emails do
  @moduledoc """
  Swoosh notification emails for consulting and contact form submissions.
  """
  import Swoosh.Email

  alias ZacharySite.Contact.Inquiry

  @contact_inbox {"Zachary Darland", "contact@zacharydarland.com"}

  def inquiry_notification(%Inquiry{} = inquiry) do
    org_line =
      if inquiry.organization, do: "Organization: #{inquiry.organization}\n", else: ""

    new()
    |> to(@contact_inbox)
    |> from(@contact_inbox)
    |> reply_to({inquiry.name, inquiry.email})
    |> subject("[zacharydarland.com] Inquiry from #{inquiry.name}")
    |> text_body("""
    New inquiry submitted on zacharydarland.com/contact

    Name: #{inquiry.name}
    Email: #{inquiry.email}
    #{org_line}
    Message:
    #{inquiry.message}
    """)
  end
end
