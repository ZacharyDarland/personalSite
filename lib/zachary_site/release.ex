defmodule ZacharySite.Release do
  @moduledoc """
  Used for executing DB release tasks when run in production without Mix
  installed.
  """
  @app :zachary_site

  def migrate do
    load_app()

    for repo <- repos() do
      {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :up, all: true))
    end
  end

  def rollback(repo, version) do
    load_app()
    {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :down, to: version))
  end

  @doc """
  Prints newsletter subscribers to stdout in `:emails` or `:csv` format.
  """
  def dump_subscribers(format \\ :emails) when format in [:emails, :csv] do
    previous_level = Logger.level()
    # Suppress info logs so terminal output can be copied or piped cleanly.
    Logger.configure(level: :error)

    try do
      load_app()

      {:ok, output, _} =
        Ecto.Migrator.with_repo(ZacharySite.Repo, fn repo ->
          repo
          |> ZacharySite.Newsletter.list_subscribers()
          |> ZacharySite.Newsletter.format_subscribers(format)
        end)

      IO.write(output)
    after
      Logger.configure(level: previous_level)
    end
  end

  defp repos do
    Application.fetch_env!(@app, :ecto_repos)
  end

  defp load_app do
    # Many platforms require SSL when connecting to the database
    Application.ensure_all_started(:ssl)
    Application.ensure_loaded(@app)
  end
end
