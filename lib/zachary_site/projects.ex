defmodule ZacharySite.Projects do
  @moduledoc """
  Ledger of active projects, utilities, and archived experiments, backing
  Home, /projects, and dedicated /projects/:slug detail pages.
  """

  defmodule NotFoundError do
    defexception [:message, plug_status: 404]
  end

  @projects [
    %{
      slug: "effortless-time-clock",
      name: "Effortless Time Clock",
      status: :in_progress,
      status_label: "In Progress",
      kind: "Web App",
      summary:
        "Flat-rate ($25/month per organization) employee time clock, payroll timesheets, and encrypted onboarding paperwork for small teams.",
      overview: [
        "Effortless Time Clock is a multi-tenant Phoenix LiveView web app built for small teams that want reliable punch tracking, overtime alerts, payroll CSV exports, and digital onboarding paperwork without enterprise HR pricing or bloat.",
        "Every organization gets a dedicated shop-floor kiosk URL, an interactive manager board updated over Phoenix PubSub, pure-Elixir CSV/XLSX roster import, and a browser-side PDF form-filling and signing pipeline backed by per-record AES-256-GCM encryption at rest."
      ],
      highlights: [
        "Built on Elixir, Phoenix LiveView 1.2, PostgreSQL 17, and Tailwind CSS v4 with zero Node/npm build dependencies.",
        "Browser-side PDF rendering (PDF.js) and AcroForm/overlay stamping (pdf-lib) so the Docker image ships without LibreOffice, Poppler, or headless Chromium.",
        "Envelope encryption (HKDF-SHA-256 + AES-256-GCM) via Erlang :crypto with per-record salt, IV, and organization/employee-bound AAD.",
        "Flat $25/month per organization with unlimited employees and an interactive no-login demo workspace."
      ],
      stack: ["Elixir", "Phoenix LiveView", "PostgreSQL", "PDF.js", "pdf-lib"],
      screenshots: [
        %{
          src: "/images/etc-demo.webp",
          alt: "Effortless Time Clock interactive shop floor kiosk and live manager dashboard",
          caption:
            "Shop floor kiosk punch flow synced in real time with the manager dashboard and payroll summary.",
          width: 1280,
          height: 800,
          orientation: :landscape
        },
        %{
          src: "/images/etc-home.webp",
          alt: "Effortless Time Clock landing page and weekly hours overview",
          caption: "Public overview and flat-rate pricing for small business teams.",
          width: 1280,
          height: 800,
          orientation: :landscape
        }
      ],
      links: [
        %{
          label: "effortlesstimeclock.com",
          url: "https://effortlesstimeclock.com",
          external?: true,
          primary?: true
        }
      ],
      post_ids: [
        "effortless-time-clock-document-form-filling",
        "building-effortless-time-clock"
      ],
      url: "/projects/effortless-time-clock",
      external?: false,
      featured: true,
      updated_at: ~D[2026-12-05]
    },
    %{
      slug: "restaurant-journal",
      name: "Restaurant Journal",
      status: :in_progress,
      status_label: "In Progress",
      kind: "Mobile App",
      summary:
        "Offline-first dining journal for Android and iOS. Track dishes worth ordering again, save crisp menu photos, and surface nearby spots automatically via GPS.",
      overview: [
        "Restaurant Journal is a private, local-first mobile app built with React Native, Expo, and TypeScript. Instead of noisy public reviews or buried camera-roll photos, it keeps your own dish notes, ratings, and menu photos organized per restaurant on your device.",
        "When you walk into a spot, foreground GPS paired with the Google Places API pulls up nearby restaurants automatically, deduplicates against your existing journal, and caches cover photos locally as WebP files."
      ],
      highlights: [
        "React Native + Expo SDK + TypeScript with synchronous expo-sqlite in WAL mode and RFC 9562 UUIDv7 primary keys.",
        "Two-tier WebP photo compression: 2400px @ 0.85 quality for readable menu text, 1600px @ 0.72 for dish and cover photos.",
        "Nearby detection via expo-location and Google Places API (New) v1 with strict field masks, Haversine distance sorting, and offline GPS fallback.",
        "Pre-engineered with soft deletes, sync_status flags, and relative photo paths for an optional future cloud sync backend."
      ],
      stack: ["React Native", "Expo", "TypeScript", "SQLite", "Google Places API"],
      screenshots: [
        %{
          src: "/images/rj-home.webp",
          alt: "Restaurant Journal home screen showing nearby spots and recent journal entries",
          caption:
            "Home feed combining nearby GPS matches (with In Journal badges) and recent visits.",
          width: 720,
          height: 1435,
          orientation: :portrait
        },
        %{
          src: "/images/rj-log-visit.webp",
          alt: "Restaurant Journal log visit screen with ratings and dish verdicts",
          caption:
            "Fast table-side visit logger with 1-5 ratings and Get Again / Okay / Skip dish verdicts.",
          width: 720,
          height: 1561,
          orientation: :portrait
        }
      ],
      links: [
        %{
          label: "Privacy Policy",
          url: "/privacy/restaurant-journal",
          external?: false,
          primary?: false
        }
      ],
      post_ids: [
        "signing-up-for-google-play-and-apple-app-store",
        "restaurant-journal-nearby-locations-working",
        "building-a-restaurant-journal-android-app"
      ],
      url: "/projects/restaurant-journal",
      external?: false,
      featured: true,
      updated_at: ~D[2026-12-10]
    },
    %{
      slug: "dns-email-hygiene-checker",
      name: "DNS & Email Hygiene Checker",
      status: :live,
      status_label: "Live",
      kind: "Free Micro-Tool",
      summary:
        "Zero-login LiveView inspector for MX, SPF, DMARC, and CAA records with plain-English remediation hints for small IT teams.",
      overview: [
        "A lightweight diagnostic utility running directly inside this Phoenix LiveView site. Enter any domain to query live MX, SPF, DMARC, and CAA DNS records using Erlang's built-in :inet_res resolver.",
        "Built for quick deliverability checks during client migrations and new domain setups, with zero logging or tracking."
      ],
      highlights: [
        "Live DNS lookups powered directly by Erlang :inet_res with 3-second timeouts.",
        "Flags missing records, SPF +all misconfigurations, monitoring-only DMARC p=none policies, and missing CAA hardening.",
        "Nothing is logged, cached across users, or stored in a database."
      ],
      stack: ["Phoenix LiveView", "Erlang :inet_res"],
      screenshots: [],
      links: [
        %{label: "Open DNS Checker", url: "/tools/dns-check", external?: false, primary?: true}
      ],
      post_ids: [],
      url: "/projects/dns-email-hygiene-checker",
      external?: false,
      featured: false,
      updated_at: ~D[2026-11-24]
    }
  ]

  def all_projects, do: @projects

  def get_project_by_slug!(slug) when is_binary(slug) do
    Enum.find(@projects, &(&1.slug == slug)) ||
      raise NotFoundError, "project with slug=#{inspect(slug)} not found"
  end

  def featured_projects do
    Enum.filter(@projects, & &1.featured)
  end

  def in_progress_projects do
    @projects
    |> Enum.filter(&(&1.status == :in_progress))
    |> Enum.sort_by(& &1.updated_at, {:desc, Date})
  end

  def recently_touched(limit \\ 2) do
    @projects
    |> Enum.sort_by(& &1.updated_at, {:desc, Date})
    |> Enum.take(limit)
  end

  def available_statuses do
    present = MapSet.new(@projects, & &1.status)

    [
      {"live", "Live", :live},
      {"in_progress", "In Progress", :in_progress},
      {"archived", "Archived", :archived}
    ]
    |> Enum.filter(fn {_key, _label, atom} -> MapSet.member?(present, atom) end)
    |> Enum.map(fn {key, label, _atom} -> {key, label} end)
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
