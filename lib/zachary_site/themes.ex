defmodule ZacharySite.Themes do
  @moduledoc """
  Registry and cookie validation for all site themes.
  """

  @groups ["Default", "Craft & Style", "Living Scenes"]

  @themes [
    # Default
    %{
      id: "system",
      name: "System (Auto)",
      group: "Default",
      tagline: "Follows your OS light or dark setting",
      swatches: ["#FAF9F6", "#0F1419", "#15803D"]
    },
    %{
      id: "light",
      name: "Paper & Pine",
      group: "Default",
      tagline: "Warm archival paper and forest green",
      swatches: ["#FAF9F6", "#0F172A", "#15803D"]
    },
    %{
      id: "dark",
      name: "Paper & Pine (Dark)",
      group: "Default",
      tagline: "Calm charcoal slate and pine emerald",
      swatches: ["#0F1419", "#F1F5F9", "#22C55E"]
    },

    # Craft & Style
    %{
      id: "tokyo-midnight",
      name: "Tokyo Midnight",
      group: "Craft & Style",
      tagline: "Deep indigo night, cobalt & violet",
      swatches: ["#1A1B26", "#7AA2F7", "#BB9AF7"]
    },
    %{
      id: "crt-amber",
      name: "CRT Amber",
      group: "Craft & Style",
      tagline: "Phosphor amber terminal & scanlines",
      swatches: ["#0B0800", "#FFB000", "#784D00"]
    },
    %{
      id: "retro-os",
      name: "Retro OS",
      group: "Craft & Style",
      tagline: "90s desktop teal & 3D beveled windows",
      swatches: ["#008080", "#C0C0C0", "#000080"]
    },
    %{
      id: "corgi",
      name: "Corgi Mode",
      group: "Craft & Style",
      tagline: "Warm biscuit cream, foxy ginger & paws",
      swatches: ["#FFF7EB", "#D97706", "#3B2314"]
    },
    %{
      id: "brutalist-metal",
      name: "Brutalist Metal",
      group: "Craft & Style",
      tagline: "Hard borders, zero radius, bone & crimson",
      swatches: ["#09090B", "#F4F4EE", "#DC2626"]
    },

    # Living Scenes
    %{
      id: "forest",
      name: "Forest",
      group: "Living Scenes",
      tagline: "Swaying pine silhouettes & fireflies",
      swatches: ["#0B1712", "#1F3B2C", "#FACC15"]
    },
    %{
      id: "monsoon",
      name: "Monsoon Night",
      group: "Living Scenes",
      tagline: "Rainfall over Japanese eaves & lanterns",
      swatches: ["#0B101D", "#1E293B", "#F59E0B"]
    },
    %{
      id: "volcano",
      name: "Volcano",
      group: "Living Scenes",
      tagline: "Erupting caldera, embers & falling ash",
      swatches: ["#140A08", "#F97316", "#EF4444"]
    },
    %{
      id: "aquarium",
      name: "Aquarium",
      group: "Living Scenes",
      tagline: "Coral, kelp & swimming reef fish",
      swatches: ["#06222E", "#14B8A6", "#FB7185"]
    },
    %{
      id: "aurora",
      name: "Aurora Borealis",
      group: "Living Scenes",
      tagline: "Emerald & violet northern lights",
      swatches: ["#050B14", "#34D399", "#A78BFA"]
    },
    %{
      id: "orbital",
      name: "Orbital Space",
      group: "Living Scenes",
      tagline: "Starfield & glowing Earth horizon",
      swatches: ["#030712", "#38BDF8", "#E0F2FE"]
    },
    %{
      id: "packet-sniffer",
      name: "Packet Sniffer",
      group: "Living Scenes",
      tagline: "Live hex & TCP/DNS margin telemetry",
      swatches: ["#070D0B", "#10B981", "#064E3B"]
    },
    %{
      id: "outrun",
      name: "Outrun Synthwave",
      group: "Living Scenes",
      tagline: "Sliced sunset & scrolling neon grid",
      swatches: ["#130926", "#F43F5E", "#22D3EE"]
    },
    %{
      id: "red-rock",
      name: "Red-Rock Dusk",
      group: "Living Scenes",
      tagline: "Southwest canyon mesas under desert dusk",
      swatches: ["#1F1016", "#EA580C", "#FDBA74"]
    }
  ]

  @valid_ids MapSet.new(@themes, & &1.id)

  def all, do: @themes

  def ids, do: Enum.map(@themes, & &1.id)

  def grouped do
    Enum.map(@groups, fn group ->
      {group, Enum.filter(@themes, &(&1.group == group))}
    end)
  end

  def valid_theme(theme) when is_binary(theme) do
    if MapSet.member?(@valid_ids, theme), do: theme, else: "system"
  end

  def valid_theme(_), do: "system"
end
