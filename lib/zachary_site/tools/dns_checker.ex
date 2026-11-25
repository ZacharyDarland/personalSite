defmodule ZacharySite.Tools.DnsChecker do
  @moduledoc """
  Zero-login DNS & Email Security Hygiene inspector using Erlang's built-in :inet_res.
  Supports dependency-injected lookup functions for deterministic testing.
  """

  @domain_regex ~r/^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$/

  @type status :: :pass | :warn | :missing

  @type check_result :: %{
          key: atom(),
          label: String.t(),
          status: status(),
          summary: String.t(),
          records: [String.t()],
          hint: String.t()
        }

  @type report :: %{
          domain: String.t(),
          checked_at: DateTime.t(),
          overall_status: status(),
          checks: [check_result()]
        }

  def normalize_domain(input) when is_binary(input) do
    input
    |> String.trim()
    |> String.downcase()
    |> String.replace(~r{^https?://}, "")
    |> String.split(~r{[/?#]}, parts: 2)
    |> List.first("")
    |> String.split(":", parts: 2)
    |> List.first("")
    |> String.trim_trailing(".")
  end

  def normalize_domain(_), do: ""

  def valid_domain?(domain) when is_binary(domain) do
    String.length(domain) <= 253 and Regex.match?(@domain_regex, domain)
  end

  @spec check(String.t(), keyword()) :: {:ok, report()} | {:error, String.t()}
  def check(raw_input, opts \\ []) do
    domain = normalize_domain(raw_input)

    if valid_domain?(domain) do
      resolver = Keyword.get(opts, :resolver, &default_lookup/3)
      char_domain = String.to_charlist(domain)
      dmarc_domain = String.to_charlist("_dmarc." <> domain)

      mx_records = resolver.(char_domain, :in, :mx) |> format_mx()
      txt_records = resolver.(char_domain, :in, :txt) |> format_txt()
      dmarc_records = resolver.(dmarc_domain, :in, :txt) |> format_txt()
      caa_records = resolver.(char_domain, :in, :caa) |> format_caa()

      checks = [
        evaluate_mx(mx_records),
        evaluate_spf(txt_records),
        evaluate_dmarc(domain, dmarc_records),
        evaluate_caa(caa_records)
      ]

      {:ok,
       %{
         domain: domain,
         checked_at: DateTime.utc_now() |> DateTime.truncate(:second),
         overall_status: compute_overall_status(checks),
         checks: checks
       }}
    else
      {:error, "Enter a valid domain name like example.com or school.edu."}
    end
  end

  defp default_lookup(name, class, type) do
    :inet_res.lookup(name, class, type, timeout: 3_000)
  end

  defp format_mx(records) when is_list(records) do
    records
    |> Enum.sort_by(fn
      {prio, _host} -> prio
      _ -> 0
    end)
    |> Enum.map(fn
      {prio, host} -> "#{prio} #{to_str(host)}"
      other -> to_str(other)
    end)
  end

  defp format_mx(_), do: []

  defp format_txt(records) when is_list(records) do
    Enum.map(records, fn
      chunks when is_list(chunks) ->
        chunks |> Enum.map(&to_str/1) |> Enum.join("")

      other ->
        to_str(other)
    end)
  end

  defp format_txt(_), do: []

  defp format_caa(records) when is_list(records) do
    Enum.map(records, fn
      {flags, tag, val} -> "#{flags} #{to_str(tag)} \"#{to_str(val)}\""
      other -> to_str(other)
    end)
  end

  defp format_caa(_), do: []

  defp to_str(val) when is_binary(val), do: val
  defp to_str(val) when is_list(val), do: List.to_string(val)
  defp to_str(val), do: inspect(val)

  defp evaluate_mx([]) do
    %{
      key: :mx,
      label: "MX (Mail Exchange)",
      status: :missing,
      summary: "No MX records published for this domain.",
      records: [],
      hint:
        "If this domain sends or receives email, add MX records for your mail provider (for example Google Workspace or Fastmail). If it is web-only, also set a null MX (`0 .`) and strict SPF (`v=spf1 -all`)."
    }
  end

  defp evaluate_mx(mx_records) do
    %{
      key: :mx,
      label: "MX (Mail Exchange)",
      status: :pass,
      summary: "Found #{length(mx_records)} MX record(s).",
      records: mx_records,
      hint: "Mail routing is present. Confirm priorities match your intended provider."
    }
  end

  defp evaluate_spf(txt_records) do
    spf_records =
      Enum.filter(txt_records, fn txt ->
        String.starts_with?(String.downcase(String.trim(txt)), "v=spf1")
      end)

    cond do
      spf_records == [] ->
        %{
          key: :spf,
          label: "SPF (Sender Policy Framework)",
          status: :missing,
          summary: "No v=spf1 TXT record found.",
          records: [],
          hint:
            "Publish a single SPF TXT record authorizing only real mail senders, e.g. `v=spf1 include:_spf.google.com ~all`."
        }

      length(spf_records) > 1 ->
        %{
          key: :spf,
          label: "SPF (Sender Policy Framework)",
          status: :warn,
          summary:
            "Multiple SPF records found (#{length(spf_records)}). RFC 7208 invalidates duplicates.",
          records: spf_records,
          hint:
            "Merge all `include:` mechanisms into one single `v=spf1 ...` TXT record so receivers do not PermError."
        }

      String.contains?(hd(spf_records), "+all") ->
        %{
          key: :spf,
          label: "SPF (Sender Policy Framework)",
          status: :warn,
          summary: "SPF uses `+all`, allowing any server on the internet to spoof this domain.",
          records: spf_records,
          hint: "Replace `+all` with `~all` (softfail) or `-all` (hardfail)."
        }

      true ->
        %{
          key: :spf,
          label: "SPF (Sender Policy Framework)",
          status: :pass,
          summary: "Single valid v=spf1 policy found.",
          records: spf_records,
          hint: "Keep authorized senders tight and stay under the 10-DNS-lookup limit."
        }
    end
  end

  defp evaluate_dmarc(domain, dmarc_records) do
    policies =
      Enum.filter(dmarc_records, fn txt ->
        String.starts_with?(String.downcase(String.trim(txt)), "v=dmarc1")
      end)

    cond do
      policies == [] ->
        %{
          key: :dmarc,
          label: "DMARC (_dmarc.#{domain})",
          status: :missing,
          summary: "No DMARC record found at _dmarc.#{domain}.",
          records: [],
          hint:
            "Start with monitoring at `_dmarc.#{domain}`: `v=DMARC1; p=none; rua=mailto:dmarc@#{domain}` then move to `p=quarantine` or `p=reject`."
        }

      Enum.any?(policies, &Regex.match?(~r/\bp=(quarantine|reject)\b/i, &1)) ->
        %{
          key: :dmarc,
          label: "DMARC (_dmarc.#{domain})",
          status: :pass,
          summary: "Enforcing DMARC policy (`quarantine` or `reject`) is active.",
          records: policies,
          hint: "Ensure DKIM and SPF alignment remain healthy for all transactional mailers."
        }

      true ->
        %{
          key: :dmarc,
          label: "DMARC (_dmarc.#{domain})",
          status: :warn,
          summary: "DMARC is present in monitoring-only mode (`p=none`).",
          records: policies,
          hint:
            "Once aggregate `rua` reports look clean, tighten `p=none` to `p=quarantine` or `p=reject` to block spoofing."
        }
    end
  end

  defp evaluate_caa([]) do
    %{
      key: :caa,
      label: "CAA (Certificate Authority Authorization)",
      status: :warn,
      summary: "No CAA records published; any public CA can issue certificates for this domain.",
      records: [],
      hint:
        "Optional hardening: restrict issuance to your CA, e.g. `0 issue \"letsencrypt.org\"`."
    }
  end

  defp evaluate_caa(caa_records) do
    %{
      key: :caa,
      label: "CAA (Certificate Authority Authorization)",
      status: :pass,
      summary: "Found #{length(caa_records)} CAA restriction(s).",
      records: caa_records,
      hint: "Only listed Certificate Authorities may issue TLS certificates."
    }
  end

  defp compute_overall_status(checks) do
    statuses = Enum.map(checks, & &1.status)

    cond do
      :missing in statuses -> :missing
      :warn in statuses -> :warn
      true -> :pass
    end
  end
end
