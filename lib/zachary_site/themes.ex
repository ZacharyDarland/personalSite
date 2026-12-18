defmodule ZacharySite.Themes do
  @moduledoc """
  Registry and cookie validation for all site themes.
  """

  @groups ["Default", "Themes"]

  @themes [
    # Default
    %{
      id: "system",
      name: "System (Auto)",
      group: "Default",
      swatches: ["#FAF9F6", "#0F1419", "#1A45C4"]
    },
    %{
      id: "light",
      name: "Paper & Pine",
      group: "Default",
      swatches: ["#FAF9F6", "#0F172A", "#1A45C4"]
    },
    %{
      id: "dark",
      name: "Paper & Pine (Dark)",
      group: "Default",
      swatches: ["#0F1419", "#F1F5F9", "#4586FF"]
    },

    # Themes
    %{
      id: "aquarium",
      name: "Aquarium",
      group: "Themes",
      swatches: ["#06222E", "#14B8A6", "#FB7185"]
    },
    %{
      id: "aurora",
      name: "Aurora Borealis",
      group: "Themes",
      swatches: ["#050B14", "#34D399", "#A78BFA"]
    },
    %{
      id: "corgi",
      name: "Corgi Time",
      group: "Themes",
      swatches: ["#FFF7EB", "#B45309", "#3B2314"]
    },
    %{
      id: "crt-amber",
      name: "CRT Amber",
      group: "Themes",
      swatches: ["#0B0800", "#FFB000", "#784D00"]
    },
    %{
      id: "forest",
      name: "Forest",
      group: "Themes",
      swatches: ["#0B1712", "#1F3B2C", "#FACC15"]
    },
    %{
      id: "heavy-metal",
      name: "Heavy Metal",
      group: "Themes",
      swatches: ["#08080A", "#DC2626", "#E5E5E0"]
    },
    %{
      id: "monsoon",
      name: "Monsoon Night",
      group: "Themes",
      swatches: ["#0B101D", "#1E293B", "#F59E0B"]
    },
    %{
      id: "orbital",
      name: "Orbital Space",
      group: "Themes",
      swatches: ["#030712", "#38BDF8", "#E0F2FE"]
    },
    %{
      id: "outrun",
      name: "Outrun Synthwave",
      group: "Themes",
      swatches: ["#130926", "#F43F5E", "#22D3EE"]
    },
    %{
      id: "red-rock",
      name: "Red-Rock Dusk",
      group: "Themes",
      swatches: ["#1F1016", "#EA580C", "#FDBA74"]
    },
    %{
      id: "retro-os",
      name: "Retro OS",
      group: "Themes",
      swatches: ["#008080", "#C0C0C0", "#000080"]
    },
    %{
      id: "tokyo-midnight",
      name: "Tokyo Midnight",
      group: "Themes",
      swatches: ["#1A1B26", "#7AA2F7", "#BB9AF7"]
    },
    %{
      id: "volcano",
      name: "Volcano",
      group: "Themes",
      swatches: ["#140A08", "#F97316", "#EF4444"]
    }
  ]

  @valid_ids MapSet.new(@themes, & &1.id)

  @scene_themes MapSet.new(~w(
    crt-amber corgi heavy-metal forest monsoon volcano aquarium aurora orbital outrun red-rock
  ))

  def scene_themes, do: MapSet.to_list(@scene_themes)

  def has_scene?(theme) when is_binary(theme), do: MapSet.member?(@scene_themes, theme)
  def has_scene?(_), do: false

  def all, do: @themes

  def ids, do: Enum.map(@themes, & &1.id)

  def grouped do
    Enum.map(@groups, fn group ->
      themes = Enum.filter(@themes, &(&1.group == group))

      themes =
        if group == "Default" do
          themes
        else
          Enum.sort_by(themes, &String.downcase(&1.name))
        end

      {group, themes}
    end)
  end

  def valid_theme("brutalist-metal"), do: "heavy-metal"

  def valid_theme(theme) when is_binary(theme) do
    if MapSet.member?(@valid_ids, theme), do: theme, else: "system"
  end

  def valid_theme(_), do: "system"
end
