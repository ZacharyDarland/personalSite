defmodule ZacharySite.Projects do
  @moduledoc """
  Ledger of active projects, utilities, and archived experiments.
  """

  @projects [
    %{
      slug: "effortless-time-clock",
      name: "Effortless Time Clock",
      status: :in_progress,
      status_label: "In Progress",
      kind: "Web App",
      summary:
        "Simple online tool for managing employees, tracking their time, and handling onboarding paperwork.",
      stack: ["Web App", "Time Tracking", "Onboarding"],
      url: "/blog/effortless-time-clock-document-form-filling",
      external?: false,
      featured: true,
      updated_at: ~D[2026-12-05]
    },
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
      featured: true,
      updated_at: ~D[2026-11-25]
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
      featured: false,
      updated_at: ~D[2026-11-24]
    }
  ]

  def all_projects, do: @projects

  def featured_projects do
    Enum.filter(@projects, & &1.featured)
  end

  def recently_touched(limit \\ 2) do
    @projects
    |> Enum.sort_by(& &1.updated_at, {:desc, Date})
    |> Enum.take(limit)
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
