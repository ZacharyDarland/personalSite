defmodule ZacharySiteWeb.Router do
  use ZacharySiteWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {ZacharySiteWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug ZacharySiteWeb.Plugs.Theme
  end

  scope "/", ZacharySiteWeb do
    pipe_through :browser

    live "/", HomeLive, :index
    live "/projects", ProjectsLive, :index
    live "/blog", WritingLive.Index, :index
    live "/blog/:id", WritingLive.Show, :show
    live "/tools", ToolsLive.Index, :index
    live "/tools/dns-check", ToolsLive.DnsCheck, :index
    live "/now", NowLive, :index
    live "/privacy/restaurant-journal", PrivacyLive.RestaurantJournal, :index
  end

  scope "/", ZacharySiteWeb do
    get "/rss.xml", FeedController, :rss
    get "/sitemap.xml", FeedController, :sitemap
    get "/llms.txt", FeedController, :llms
    get "/healthz", FeedController, :healthz
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:zachary_site, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: ZacharySiteWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
