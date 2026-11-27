defmodule ZacharySite.ThemesTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Themes

  test "defines all 17 themes across 3 groups" do
    themes = Themes.all()
    assert length(themes) == 17

    grouped = Themes.grouped()
    assert Enum.map(grouped, &elem(&1, 0)) == ["Default", "Craft & Style", "Living Scenes"]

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
