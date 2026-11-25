defmodule ZacharySite.Tools.DnsCheckerTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Tools.DnsChecker

  test "normalizes URLs and validates hostnames" do
    assert DnsChecker.normalize_domain("HTTPS://Example.COM/path?x=1") == "example.com"
    assert DnsChecker.normalize_domain("school.edu.") == "school.edu"
    assert {:error, _msg} = DnsChecker.check("not a domain")
    assert {:error, _msg} = DnsChecker.check("localhost")
  end

  test "reports :pass when MX, strict SPF, enforcing DMARC, and CAA exist" do
    resolver = fn
      ~c"clean.example.org", :in, :mx ->
        [{10, ~c"aspmx.l.google.com"}]

      ~c"clean.example.org", :in, :txt ->
        [[~c"v=spf1 include:_spf.google.com ~all"]]

      ~c"_dmarc.clean.example.org", :in, :txt ->
        [[~c"v=DMARC1; p=reject; rua=mailto:d@clean.example.org"]]

      ~c"clean.example.org", :in, :caa ->
        [{0, ~c"issue", ~c"letsencrypt.org"}]
    end

    assert {:ok, report} = DnsChecker.check("clean.example.org", resolver: resolver)
    assert report.overall_status == :pass
    assert Enum.all?(report.checks, &(&1.status == :pass))
  end

  test "flags :warn for p=none DMARC and +all SPF, and :missing when absent" do
    resolver = fn
      ~c"weak.example.org", :in, :mx -> [{10, ~c"mail.weak.example.org"}]
      ~c"weak.example.org", :in, :txt -> [[~c"v=spf1 +all"]]
      ~c"_dmarc.weak.example.org", :in, :txt -> []
      ~c"weak.example.org", :in, :caa -> []
    end

    assert {:ok, report} = DnsChecker.check("weak.example.org", resolver: resolver)
    assert report.overall_status == :missing

    statuses = Map.new(report.checks, &{&1.key, &1.status})
    assert statuses.mx == :pass
    assert statuses.spf == :warn
    assert statuses.dmarc == :missing
    assert statuses.caa == :warn
  end
end
