defmodule JfgenomicsWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use JfgenomicsWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block, required: true

  def app(assigns) do
    nav = [
      %{title: "Education", url: ~p"/education"},
      %{title: "Publications", url: ~p"/publications"},
      %{title: "Experience", url: ~p"/experience"},
      %{title: "Blog", url: ~p"/blog"},
      %{
        title: "CV",
        children: [
          %{title: "HTML", url: ~p"/cv"},
          %{title: "Markdown", url: ~p"/cv.md", download: "juan_felipe_ortiz_cv.md"}
        ]
      }
    ]

    assigns = assign(assigns, menu: nav)

    ~H"""
    <header class="max-lg:collapse bg-base-200 lg:mb-48 shadow-sm w-full rounded-md print:hidden">
      <input id="navbar-1-toggle" class="peer hidden" type="checkbox" />
      <label for="navbar-1-toggle" class="fixed inset-0 hidden max-lg:peer-checked:block"></label>
      <nav aria-label="Main navigation" class="collapse-title navbar">
        <div class="navbar-start">
          <label for="navbar-1-toggle" class="btn btn-ghost lg:hidden" aria-label="Toggle menu">
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-5 w-5"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M4 6h16M4 12h8m-8 6h16"
              />
            </svg>
          </label>
          <a class="text-xl font-bold whitespace-nowrap" href={~p"/"}>Juan Felipe Ortiz </a>
        </div>
        <div class="navbar-center hidden lg:flex">
          <ul class="menu menu-horizontal px-1">
            <.nav_items menu={@menu} />
          </ul>
        </div>
      </nav>

      <div class="collapse-content lg:hidden z-1">
        <ul class="menu">
          <.nav_items menu={@menu} />
        </ul>
      </div>
    </header>
    <main class="px-4 py-20 sm:px-6 lg:px-8 print:p-0">
      <div class="mx-auto max-w-7xl space-y-4 print:max-w-none">
        {render_slot(@inner_block)}
      </div>
    </main>

    <.flash_group flash={@flash} />
    """
  end

  # Navigation links, rendered in both the desktop and the mobile menu.
  attr :menu, :list, required: true

  defp nav_items(assigns) do
    ~H"""
    <li :for={item <- @menu}>
      <%= if item[:children] do %>
        <details>
          <summary>{item.title}</summary>
          <ul class="p-2 bg-base-100 rounded-box z-1 w-40 shadow">
            <li :for={child <- item.children}>
              <a href={child.url} download={child[:download]}>{child.title}</a>
            </li>
          </ul>
        </details>
      <% else %>
        <a href={item.url}>{item.title}</a>
      <% end %>
    </li>
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={show(".phx-server-error #server-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 transition-[left]" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end
end
