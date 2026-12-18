defmodule ZacharySite.Blog do
  @moduledoc """
  In-memory technical blog compiled from priv/posts/**/*.md via NimblePublisher.
  """
  alias ZacharySite.Blog.Post

  defmodule NotFoundError do
    defexception [:message, plug_status: 404]
  end

  use NimblePublisher,
    build: Post,
    from: Application.app_dir(:zachary_site, "priv/posts/**/*.md"),
    as: :posts,
    highlighters: [:makeup_elixir, :makeup_html, :makeup_json, :makeup_ts]

  @posts Enum.sort_by(@posts, & &1.date, {:desc, Date})
  @tags @posts |> Enum.flat_map(& &1.tags) |> Enum.uniq() |> Enum.sort()

  def all_posts, do: @posts

  def recent_posts(limit \\ 5) do
    Enum.take(@posts, limit)
  end

  def posts_within_days(days \\ 7, today \\ Date.utc_today())
      when is_integer(days) and days >= 0 do
    cutoff = Date.add(today, -days)

    Enum.filter(@posts, fn post ->
      Date.compare(post.date, cutoff) != :lt and Date.compare(post.date, today) != :gt
    end)
  end

  def all_tags, do: @tags

  def get_post_by_id!(id) do
    Enum.find(@posts, &(&1.id == id)) ||
      raise NotFoundError, "post with id=#{inspect(id)} not found"
  end

  def get_posts_by_tag(tag) do
    Enum.filter(@posts, &(tag in &1.tags))
  end

  def posts_by_ids(ids) when is_list(ids) do
    id_set = MapSet.new(ids)
    Enum.filter(@posts, &MapSet.member?(id_set, &1.id))
  end

  def adjacent_posts(id) when is_binary(id) do
    case Enum.find_index(@posts, &(&1.id == id)) do
      nil ->
        %{newer: nil, older: nil}

      idx ->
        newer = if idx > 0, do: Enum.at(@posts, idx - 1), else: nil
        older = Enum.at(@posts, idx + 1)
        %{newer: newer, older: older}
    end
  end

  def suggest_tags(query, active_tag \\ "all", limit \\ 6) do
    normalized =
      query
      |> to_string()
      |> String.trim()
      |> String.trim_leading("#")
      |> String.downcase()

    if normalized == "" do
      []
    else
      @tags
      |> Enum.reject(&(&1 == active_tag))
      |> Enum.filter(&String.contains?(String.downcase(&1), normalized))
      |> Enum.sort_by(fn tag ->
        {not String.starts_with?(String.downcase(tag), normalized), tag}
      end)
      |> Enum.take(limit)
    end
  end

  def search_posts(tag \\ nil, query \\ "") do
    normalized_query =
      query
      |> to_string()
      |> String.trim()
      |> String.trim_leading("#")
      |> String.downcase()

    @posts
    |> filter_by_tag(tag)
    |> filter_by_query(normalized_query)
  end

  defp filter_by_tag(posts, nil), do: posts
  defp filter_by_tag(posts, ""), do: posts
  defp filter_by_tag(posts, "all"), do: posts
  defp filter_by_tag(posts, tag), do: Enum.filter(posts, &(tag in &1.tags))

  defp filter_by_query(posts, ""), do: posts

  defp filter_by_query(posts, q) do
    Enum.filter(posts, fn post ->
      String.contains?(String.downcase(post.title), q) or
        String.contains?(String.downcase(post.description), q) or
        Enum.any?(post.tags, &String.contains?(String.downcase(&1), q))
    end)
  end
end
