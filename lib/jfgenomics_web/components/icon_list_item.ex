defmodule JfgenomicsWeb.IconListItem do
  @moduledoc """
  List row with a title/subtitle and trailing pill badges. Used for the
  Presentations list on the Publications page and the Awards and Courses
  lists on the Education page.

  Wrap the items in a `<ul>` with divide/border styles:

      <ul class="mt-6 divide-y divide-base-300 rounded-box border border-base-300 bg-base-100 shadow-sm">
        <.icon_list_item
          :for={award <- @awards}
          title={award.name}
          subtitle={award.institution}
          badges={[award.time]}
        />
      </ul>
  """
  use Phoenix.Component

  @doc """
  Renders a list row.

  ## Attributes
  - `title` - main row text, e.g. an award or course name (required)
  - `subtitle` - secondary row text, e.g. the institution
  - `badges` - list of strings rendered as trailing pills, e.g. `["2020 - 2021"]`
  - `class` - optional additional CSS classes
  """
  attr :title, :string, required: true
  attr :subtitle, :string, default: nil
  attr :badges, :list, default: []
  attr :class, :string, default: ""

  def icon_list_item(assigns) do
    ~H"""
    <li class={[
      "flex flex-col items-start gap-2 p-4 sm:flex-row sm:items-center sm:gap-x-4 sm:p-5",
      @class
    ]}>
      <div class="min-w-0 flex-1">
        <p class="font-semibold">{@title}</p>
        <p :if={@subtitle} class="text-sm text-base-content/70">{@subtitle}</p>
      </div>
      <div class="flex flex-wrap items-center gap-1.5 sm:justify-end sm:gap-2">
        <span
          :for={badge <- @badges}
          class="rounded-full border border-base-300 bg-base-200/60 px-2 py-0.5 text-xs font-medium sm:px-3 sm:py-1 sm:text-sm"
        >
          {badge}
        </span>
      </div>
    </li>
    """
  end
end
