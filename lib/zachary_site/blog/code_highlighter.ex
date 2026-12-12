defmodule ZacharySite.Blog.CodeHighlighter do
  @moduledoc """
  Compile-time HTML post-processor for NimblePublisher blog posts:
    * Generates deterministic heading IDs and anchor links on <h2> and <h3>
    * Stamps normalized `data-lang` badges onto fenced <pre> blocks
    * Applies lightweight pure-Elixir syntax highlighting to YAML and Bash/Shell blocks
      (using the same `.makeup` CSS token classes as Makeup Elixir/HTML/JSON/TS)
  """

  @bash_keywords ~w(if then else elif fi for do done while case esac in function export local return)
  @bash_builtins ~w(sudo ufw docker adb cat ss grep echo cd ls mkdir rm cp mv chmod chown systemctl apt curl git mix)

  def enhance_html(html) when is_binary(html) do
    html
    |> add_heading_anchors()
    |> enhance_code_blocks()
  end

  defp add_heading_anchors(html) do
    {parts, _used} =
      Regex.split(~r/<(h[23])([^>]*)>(.*?)<\/\1>/s, html, include_captures: true)
      |> Enum.map_reduce(MapSet.new(), fn chunk, used ->
        case Regex.run(~r/^<(h[23])([^>]*)>(.*?)<\/\1>$/s, chunk) do
          [_, tag, attrs, inner] ->
            plain = strip_tags(inner)
            base_slug = slugify(plain)
            {slug, used} = unique_slug(base_slug, used)

            updated_attrs =
              if String.contains?(attrs, "id="), do: attrs, else: ~s(#{attrs} id="#{slug}")

            anchor =
              ~s(<a href="##{slug}" class="heading-anchor" aria-label="Link to #{escape_attr(plain)}">#</a>)

            {"<#{tag}#{updated_attrs}>#{inner}#{anchor}</#{tag}>", used}

          nil ->
            {chunk, used}
        end
      end)

    IO.iodata_to_binary(parts)
  end

  defp enhance_code_blocks(html) do
    Regex.replace(~r/<pre([^>]*)><code([^>]*)>(.*?)<\/code><\/pre>/s, html, fn full,
                                                                               pre_attrs,
                                                                               code_attrs,
                                                                               inner ->
      lang = detect_lang(pre_attrs, code_attrs)

      pre_attrs_with_lang =
        if lang && !String.contains?(pre_attrs, "data-lang=") do
          ~s(#{pre_attrs} data-lang="#{lang}")
        else
          pre_attrs
        end

      already_makeup? =
        String.contains?(pre_attrs, "makeup") or String.contains?(code_attrs, "makeup")

      cond do
        already_makeup? ->
          "<pre#{pre_attrs_with_lang}><code#{code_attrs}>#{inner}</code></pre>"

        lang == "yaml" ->
          highlighted = highlight_yaml(inner)

          "<pre#{add_makeup_class(pre_attrs_with_lang)}><code#{code_attrs}>#{highlighted}</code></pre>"

        lang == "bash" ->
          highlighted = highlight_bash(inner)

          "<pre#{add_makeup_class(pre_attrs_with_lang)}><code#{code_attrs}>#{highlighted}</code></pre>"

        lang != nil ->
          "<pre#{pre_attrs_with_lang}><code#{code_attrs}>#{inner}</code></pre>"

        true ->
          full
      end
    end)
  end

  defp detect_lang(pre_attrs, code_attrs) do
    combined = pre_attrs <> " " <> code_attrs

    raw =
      case Regex.run(~r/(?:class="[^"]*\b(?:language-)?([a-z0-9_+-]+)\b[^"]*")/i, combined) do
        [_, found] ->
          find_language_token(combined) || found

        nil ->
          nil
      end

    normalize_lang(raw)
  end

  defp find_language_token(attrs) do
    case Regex.run(~r/language-([a-z0-9_+-]+)/i, attrs) do
      [_, lang] ->
        lang

      nil ->
        case Regex.run(~r/class="([^"]+)"/, attrs) do
          [_, classes] ->
            classes
            |> String.split(~r/\s+/, trim: true)
            |> Enum.reject(&(&1 in ["highlight", "makeup", "code"]))
            |> List.first()

          nil ->
            nil
        end
    end
  end

  defp normalize_lang(nil), do: nil

  defp normalize_lang(lang) do
    case String.downcase(lang) do
      "yml" -> "yaml"
      "yaml" -> "yaml"
      "sh" -> "bash"
      "shell" -> "bash"
      "zsh" -> "bash"
      "bash" -> "bash"
      "ts" -> "typescript"
      "tsx" -> "typescript"
      "typescript" -> "typescript"
      "js" -> "javascript"
      "jsx" -> "javascript"
      "javascript" -> "javascript"
      "ex" -> "elixir"
      "exs" -> "elixir"
      "elixir" -> "elixir"
      "heex" -> "heex"
      "html" -> "html"
      "json" -> "json"
      "sql" -> "sql"
      "css" -> "css"
      "plaintext" -> nil
      "text" -> nil
      "highlight" -> nil
      "makeup" -> nil
      other -> other
    end
  end

  defp add_makeup_class(attrs) do
    if String.contains?(attrs, "class=") do
      Regex.replace(~r/class="([^"]*)"/, attrs, ~s(class="\\1 makeup"))
    else
      ~s(#{attrs} class="makeup")
    end
  end

  defp highlight_yaml(escaped_html) do
    escaped_html
    |> String.split("\n")
    |> Enum.map_join("\n", &highlight_yaml_line/1)
  end

  defp highlight_yaml_line(line) do
    trimmed = String.trim_leading(line)

    cond do
      String.starts_with?(trimmed, "#") ->
        ~s(<span class="c1">#{line}</span>)

      match = Regex.run(~r/^(\s*(?:-\s+)?)([A-Za-z0-9_.-]+)(:)(\s*)(.*)$/, line) ->
        [_, indent, key, colon, space, rest] = match

        ~s(#{indent}<span class="nt">#{key}</span><span class="p">#{colon}</span>#{space}#{highlight_yaml_value(rest)})

      match = Regex.run(~r/^(\s*)(-\s+)(.*)$/, line) ->
        [_, indent, dash, rest] = match
        ~s(#{indent}<span class="p">#{dash}</span>#{highlight_yaml_value(rest)})

      true ->
        line
    end
  end

  defp highlight_yaml_value(""), do: ""

  defp highlight_yaml_value(value) do
    cond do
      String.starts_with?(value, "#") ->
        ~s(<span class="c1">#{value}</span>)

      String.starts_with?(value, "&quot;") or String.starts_with?(value, "&#39;") or
        String.starts_with?(value, "\"") or String.starts_with?(value, "'") ->
        ~s(<span class="s">#{value}</span>)

      value in ["true", "false", "null", "~"] ->
        ~s(<span class="k">#{value}</span>)

      Regex.match?(~r/^\d+(?:\.\d+)?$/, value) ->
        ~s(<span class="m">#{value}</span>)

      true ->
        value
    end
  end

  defp highlight_bash(escaped_html) do
    escaped_html
    |> String.split("\n")
    |> Enum.map_join("\n", &highlight_bash_line/1)
  end

  defp highlight_bash_line(line) do
    trimmed = String.trim_leading(line)

    cond do
      trimmed == "" ->
        line

      String.starts_with?(trimmed, "#") ->
        ~s(<span class="c1">#{line}</span>)

      true ->
        {code_part, comment_part} = split_bash_comment(line)

        highlighted_code =
          Regex.replace(
            ~r/(&quot;[^&]*?&quot;|"[^"]*?"|'[^']*?'|\b[A-Za-z0-9_.-]+\b|--?[A-Za-z0-9_-]+)/,
            code_part,
            fn token ->
              cond do
                String.starts_with?(token, "&quot;") or String.starts_with?(token, "\"") or
                    String.starts_with?(token, "'") ->
                  ~s(<span class="s">#{token}</span>)

                String.starts_with?(token, "-") ->
                  ~s(<span class="na">#{token}</span>)

                token in @bash_keywords ->
                  ~s(<span class="k">#{token}</span>)

                token in @bash_builtins ->
                  ~s(<span class="nb">#{token}</span>)

                Regex.match?(~r/^\d+$/, token) ->
                  ~s(<span class="m">#{token}</span>)

                true ->
                  token
              end
            end
          )

        case comment_part do
          "" -> highlighted_code
          comment -> highlighted_code <> ~s(<span class="c1">#{comment}</span>)
        end
    end
  end

  defp split_bash_comment(line) do
    case Regex.run(~r/^(.*?)(\s+#.*)$/, line) do
      [_, before, comment] -> {before, comment}
      nil -> {line, ""}
    end
  end

  defp strip_tags(str) do
    str
    |> String.replace(~r/<[^>]*>/, "")
    |> String.replace("&amp;", "&")
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&quot;", "\"")
    |> String.replace("&#39;", "'")
    |> String.trim()
  end

  defp slugify(text) do
    text
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9\s-]/u, "")
    |> String.replace(~r/\s+/, "-")
    |> String.trim("-")
    |> case do
      "" -> "section"
      slug -> slug
    end
  end

  defp unique_slug(base, used) do
    if MapSet.member?(used, base) do
      find_unique_slug(base, 2, used)
    else
      {base, MapSet.put(used, base)}
    end
  end

  defp find_unique_slug(base, n, used) do
    candidate = "#{base}-#{n}"

    if MapSet.member?(used, candidate) do
      find_unique_slug(base, n + 1, used)
    else
      {candidate, MapSet.put(used, candidate)}
    end
  end

  defp escape_attr(str) do
    str
    |> String.replace("&", "&amp;")
    |> String.replace("\"", "&quot;")
    |> String.replace("<", "&lt;")
    |> String.replace(">", "&gt;")
  end
end
