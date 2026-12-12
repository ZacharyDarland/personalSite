defmodule ZacharySiteWeb.SEO do
  @moduledoc """
  Shared page title formatting and JSON-LD builders for zacharydarland.com.
  """

  @site_name "Zachary Darland"
  @base_url "https://zacharydarland.com"
  @default_og_image "https://zacharydarland.com/images/og-default.png"

  def base_url, do: @base_url
  def default_og_image, do: @default_og_image

  def page_title(:home), do: "#{@site_name} — Systems Engineer & Solo Software Builder"
  def page_title(title) when is_binary(title), do: "#{title} · #{@site_name}"

  def person_json_ld do
    %{
      "@context" => "https://schema.org",
      "@type" => "Person",
      "name" => @site_name,
      "url" => @base_url,
      "jobTitle" => "Systems Engineer & Solo Software Builder",
      "sameAs" => [
        "https://github.com/ZacharyDarland/",
        "https://x.com/ZacharyDarland",
        "https://www.linkedin.com/in/zdarland/"
      ]
    }
    |> Jason.encode!()
    |> String.replace("</", "<\\/")
  end

  def blog_posting_json_ld(post) do
    %{
      "@context" => "https://schema.org",
      "@type" => "BlogPosting",
      "headline" => post.title,
      "description" => post.description,
      "datePublished" => Date.to_iso8601(post.date),
      "url" => post.canonical_url,
      "image" => @default_og_image,
      "author" => %{
        "@type" => "Person",
        "name" => @site_name,
        "url" => @base_url
      }
    }
    |> Jason.encode!()
    |> String.replace("</", "<\\/")
  end
end
