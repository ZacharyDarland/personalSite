defmodule ZacharySiteWeb.ErrorHTML do
  @moduledoc """
  Themed HTML error pages rendered on 404 and 500 responses.
  """
  use ZacharySiteWeb, :html

  embed_templates "error_html/*"

  def render(template, _assigns) do
    Phoenix.Controller.status_message_from_template(template)
  end
end
