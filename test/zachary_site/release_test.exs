defmodule ZacharySite.ReleaseTest do
  use ZacharySite.DataCase, async: false

  import ExUnit.CaptureIO

  alias ZacharySite.Newsletter
  alias ZacharySite.Release

  test "dump_subscribers/1 prints plain emails and CSV output" do
    {:ok, sub1} = Newsletter.subscribe("first@example.com", "home")
    {:ok, sub2} = Newsletter.subscribe("second@example.com", "post:hello")

    emails_output = capture_io(fn -> Release.dump_subscribers(:emails) end)
    assert emails_output == "first@example.com\nsecond@example.com\n"

    csv_output = capture_io(fn -> Release.dump_subscribers(:csv) end)

    assert csv_output ==
             """
             email,source,inserted_at
             first@example.com,home,#{DateTime.to_iso8601(sub1.inserted_at)}
             second@example.com,post:hello,#{DateTime.to_iso8601(sub2.inserted_at)}
             """
  end
end
