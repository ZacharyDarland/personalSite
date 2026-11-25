defmodule ZacharySite.Projects do
  @moduledoc """
  Ledger of active projects, utilities, and archived experiments.
  """

  @projects [
    %{
      slug: "restaurant-journal",
      name: "Restaurant Journal (Working Title)",
      status: :in_progress,
      status_label: "In Progress",
      kind: "Android App",
      summary:
        "Personal restaurant journal for Android—keep notes on what you liked and didn't like, store photos of menus, and use GPS to automatically pull up the right spot when you walk in.",
      stack: ["Android", "GPS"],
      url: nil,
      external?: false,
      featured: true
    },
    %{
      slug: "dns-email-hygiene-checker",
      name: "DNS & Email Hygiene Checker",
      status: :live,
      status_label: "Live",
      kind: "Free Micro-Tool",
      summary:
        "Zero-login LiveView inspector for MX, SPF, DMARC, and CAA records with plain-English remediation hints for small IT teams.",
      stack: ["Phoenix LiveView", "Erlang :inet_res"],
      url: "/tools/dns-check",
      external?: false,
      featured: true
    }
  ]

  def all_projects, do: @projects

  def featured_projects do
    Enum.filter(@projects, & &1.featured)
  end

  def by_status(nil), do: @projects
  def by_status("all"), do: @projects
  def by_status(:all), do: @projects

  def by_status(status) when is_binary(status) do
    case status do
      "live" -> by_status(:live)
      "in_progress" -> by_status(:in_progress)
      "archived" -> by_status(:archived)
      _ -> @projects
    end
  end

  def by_status(status) when status in [:live, :in_progress, :archived] do
    Enum.filter(@projects, &(&1.status == status))
  end
end
