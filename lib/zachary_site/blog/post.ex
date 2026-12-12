defmodule ZacharySite.Blog.Post do
  @moduledoc """
  Compiled blog post struct parsed by NimblePublisher from priv/posts/**/*.md.
  """
  alias ZacharySite.Blog.CodeHighlighter

  @enforce_keys [
    :id,
    :title,
    :body,
    :description,
    :tags,
    :date,
    :canonical_url,
    :reading_time_min
  ]
  defstruct [
    :id,
    :title,
    :body,
    :description,
    :tags,
    :date,
    :canonical_url,
    :cross_post_target,
    :reading_time_min
  ]

  def build(filename, attrs, body) do
    [year, month_day_id] =
      filename
      |> Path.rootname()
      |> Path.split()
      |> Enum.take(-2)

    [month, day, id] = String.split(month_day_id, "-", parts: 3)
    date = Date.from_iso8601!("#{year}-#{month}-#{day}")

    canonical_url =
      Map.get(attrs, :canonical_url) || "https://zacharydarland.com/blog/#{id}"

    enhanced_body = CodeHighlighter.enhance_html(body)
    reading_time_min = estimate_reading_time(enhanced_body)

    struct!(
      __MODULE__,
      attrs
      |> Map.put(:id, id)
      |> Map.put(:date, date)
      |> Map.put(:body, enhanced_body)
      |> Map.put(:canonical_url, canonical_url)
      |> Map.put(:reading_time_min, reading_time_min)
      |> Map.put_new(:cross_post_target, nil)
      |> Map.put_new(:tags, [])
    )
  end

  defp estimate_reading_time(html_body) do
    word_count =
      html_body
      |> String.replace(~r/<[^>]*>/, " ")
      |> String.split(~r/\s+/, trim: true)
      |> length()

    max(1, div(word_count + 199, 200))
  end
end
