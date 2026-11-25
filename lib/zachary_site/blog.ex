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
    highlighters: [:makeup_elixir, :makeup_html]

  @posts Enum.sort_by(@posts, & &1.date, {:desc, Date})
  @tags @posts |> Enum.flat_map(& &1.tags) |> Enum.uniq() |> Enum.sort()

  def all_posts, do: @posts

  def recent_posts(limit \\ 5) do
    Enum.take(@posts, limit)
  end

  def all_tags, do: @tags

  def get_post_by_id!(id) do
    Enum.find(@posts, &(&1.id == id)) ||
      raise NotFoundError, "post with id=#{inspect(id)} not found"
  end

  def get_posts_by_tag(tag) do
    Enum.filter(@posts, &(tag in &1.tags))
  end

  def search_posts(tag \\ nil, query \\ "") do
    normalized_query = query |> to_string() |> String.trim() |> String.downcase()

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
