defmodule ZacharySite.ThemesTest do
  use ExUnit.Case, async: true

  alias ZacharySite.Themes

  test "defines 16 themes (without packet-sniffer) across Default and Themes groups" do
    themes = Themes.all()
    assert length(themes) == 16

    grouped = Themes.grouped()
    assert Enum.map(grouped, &elem(&1, 0)) == ["Default", "Themes"]

    [{"Default", default_themes}, {"Themes", other_themes}] = grouped
    assert Enum.map(default_themes, & &1.id) == ~w(system light dark)

    assert Enum.map(default_themes, & &1.name) == [
             "System (Auto)",
             "Default Light",
             "Default Dark"
           ]

    assert length(other_themes) == 13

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
             "Red-Rock Dusk",
             "Retro OS",
             "Tokyo Midnight",
             "Volcano"
           ]

    assert Enum.find(themes, &(&1.id == "corgi")).name == "Corgi Time"
    refute "packet-sniffer" in Themes.ids()

    expected = ~w(
      system light dark
      tokyo-midnight crt-amber retro-os corgi
      heavy-metal forest monsoon volcano aquarium aurora orbital outrun red-rock
    )

    assert MapSet.new(Themes.ids()) == MapSet.new(expected)
    assert Themes.has_scene?("corgi")
    assert Themes.has_scene?("aquarium")
    refute Themes.has_scene?("light")
    refute Themes.has_scene?("dark")
    refute Themes.has_scene?("packet-sniffer")
  end

  test "validates cookie values safely and migrates legacy or removed theme ids" do
    assert Themes.valid_theme("aquarium") == "aquarium"
    assert Themes.valid_theme("heavy-metal") == "heavy-metal"
    assert Themes.valid_theme("brutalist-metal") == "heavy-metal"
    assert Themes.valid_theme("tokyo-midnight") == "tokyo-midnight"
    assert Themes.valid_theme("packet-sniffer") == "system"
    assert Themes.valid_theme("unknown") == "system"
    assert Themes.valid_theme("<script>") == "system"
    assert Themes.valid_theme(nil) == "system"
  end

  test "every concrete theme in assets/css/themes.css meets WCAG 2.1 AA (>= 4.5:1) contrast" do
    css = File.read!(Path.expand("../../assets/css/themes.css", __DIR__))

    blocks =
      Regex.scan(~r/html\[data-theme="([^"]+)"\]\s*\{([^}]+)\}/, css)
      |> Map.new(fn [_, theme_id, body] ->
        vars =
          Regex.scan(~r/--([\w-]+):\s*([^;]+);/, body)
          |> Map.new(fn [_, key, val] -> {key, String.trim(val)} end)

        {theme_id, vars}
      end)

    concrete_ids = Themes.ids() -- ["system"]
    assert MapSet.new(Map.keys(blocks)) == MapSet.new(concrete_ids)

    for theme_id <- concrete_ids do
      vars = Map.fetch!(blocks, theme_id)
      # Retro OS renders all page content inside the #c0c0c0 Win95 window frame (.site-main-shell)
      surface = if theme_id == "retro-os", do: vars["bg-card"], else: vars["bg-page"]

      for fg_key <- ~w(text-primary text-body text-muted text-subtle accent) do
        ratio = contrast_ratio(vars[fg_key], surface)

        assert ratio >= 4.5,
               "Theme #{theme_id} failed WCAG AA: --#{fg_key} (#{vars[fg_key]}) on #{surface} = #{Float.round(ratio, 2)}:1"
      end

      btn_ratio = contrast_ratio(vars["accent-contrast"], vars["accent"])

      assert btn_ratio >= 4.5,
             "Theme #{theme_id} failed WCAG AA button contrast: --accent-contrast (#{vars["accent-contrast"]}) on --accent (#{vars["accent"]}) = #{Float.round(btn_ratio, 2)}:1"
    end
  end

  defp contrast_ratio(hex1, hex2) do
    l1 = relative_luminance(hex1)
    l2 = relative_luminance(hex2)
    (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
  end

  defp relative_luminance("#" <> hex) when byte_size(hex) == 6 do
    [r, g, b] =
      for <<c::binary-size(2) <- hex>> do
        v = String.to_integer(c, 16) / 255.0
        if v <= 0.03928, do: v / 12.92, else: :math.pow((v + 0.055) / 1.055, 2.4)
      end

    0.2126 * r + 0.7152 * g + 0.0722 * b
  end
end
