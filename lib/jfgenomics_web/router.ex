defmodule JfgenomicsWeb.Router do
  use JfgenomicsWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {JfgenomicsWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", JfgenomicsWeb do
    pipe_through :browser

    get "/health", HealthController, :show
    get "/", PageController, :home
    get "/education", PageController, :education
    get "/publications", PageController, :publications
    get "/experience", PageController, :experience
    get "/cv", CvController, :show
    get "/cv.md", CvController, :markdown

    get "/blog/feed.xml", FeedController, :atom
    get "/sitemap.xml", FeedController, :sitemap

    live "/blog", BlogIndexLive
    live "/blog/:id", BlogShowLive
  end

  # Other scopes may use custom stacks.
  # scope "/api", JfgenomicsWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:jfgenomics, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: JfgenomicsWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
