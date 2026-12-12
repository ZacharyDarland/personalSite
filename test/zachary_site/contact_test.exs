defmodule ZacharySite.ContactTest do
  use ZacharySite.DataCase, async: true

  import Swoosh.TestAssertions

  alias ZacharySite.Contact

  test "persists valid inquiry and sends Swoosh notification email" do
    attrs = %{
      "name" => "  Jordan Lee  ",
      "email" => "  Jordan@School.ORG ",
      "organization" => "Northside Academy",
      "message" => "Looking for help migrating our Docker services and tightening DMARC."
    }

    assert {:ok, inquiry} = Contact.submit_inquiry(attrs)
    assert inquiry.name == "Jordan Lee"
    assert inquiry.email == "jordan@school.org"
    assert inquiry.organization == "Northside Academy"
    assert length(Contact.list_inquiries()) == 1

    assert_email_sent(
      to: [{"Zachary Darland", "contact@zacharydarland.com"}],
      reply_to: {"Jordan Lee", "jordan@school.org"},
      subject: "[zacharydarland.com] Inquiry from Jordan Lee"
    )
  end

  test "validates required fields and message length" do
    assert {:error, changeset} =
             Contact.submit_inquiry(%{"name" => "A", "email" => "bad", "message" => "short"})

    errors = errors_on(changeset)
    assert errors[:name]
    assert errors[:email]
    assert errors[:message]
    assert Contact.list_inquiries() == []
  end
end
