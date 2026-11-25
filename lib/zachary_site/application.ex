defmodule ZacharySite.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ZacharySiteWeb.Telemetry,
      ZacharySite.Repo,
      {DNSCluster, query: Application.get_env(:zachary_site, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: ZacharySite.PubSub},
      # Start a worker by calling: ZacharySite.Worker.start_link(arg)
      # {ZacharySite.Worker, arg},
      # Start to serve requests, typically the last entry
      ZacharySiteWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: ZacharySite.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ZacharySiteWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
