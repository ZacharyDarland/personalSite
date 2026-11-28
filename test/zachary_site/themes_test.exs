defmodule ZacharySite.ThemesTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Themes

  test "defines all 17 themes across Default and Themes groups" do
    themes = Themes.all()
    assert length(themes) == 17

    grouped = Themes.grouped()
    assert Enum.map(grouped, &elem(&1, 0)) == ["Default", "Themes"]

    [{"Default", default_themes}, {"Themes", other_themes}] = grouped
    assert Enum.map(default_themes, & &1.id) == ~w(system light dark)
    assert length(other_themes) == 14

    assert Enum.map(other_themes, & &1.name) == [
             "Aquarium",
             "Aurora Borealis",
             "Corgi Time",
             "CRT Amber",
             "Forest",
             "Heavy Metal",
             "Monsoon Night",
             "Orbital Space",
             "Outrun Synthwave",
             "Packet Sniffer",
             "Red-Rock Dusk",
             "Retro OS",
             "Tokyo Midnight",
             "Volcano"
           ]

    assert Enum.find(themes, &(&1.id == "corgi")).name == "Corgi Time"

    expected = ~w(
      system light dark
      tokyo-midnight crt-amber retro-os corgi
      heavy-metal forest monsoon volcano aquarium aurora orbital packet-sniffer outrun red-rock
    )

    assert MapSet.new(Themes.ids()) == MapSet.new(expected)
  end

  test "validates cookie values safely and migrates brutalist-metal to heavy-metal" do
    assert Themes.valid_theme("aquarium") == "aquarium"
    assert Themes.valid_theme("heavy-metal") == "heavy-metal"
    assert Themes.valid_theme("brutalist-metal") == "heavy-metal"
    assert Themes.valid_theme("tokyo-midnight") == "tokyo-midnight"
    assert Themes.valid_theme("packet-sniffer") == "packet-sniffer"
    assert Themes.valid_theme("unknown") == "system"
    assert Themes.valid_theme("<script>") == "system"
    assert Themes.valid_theme(nil) == "system"
  end
end
