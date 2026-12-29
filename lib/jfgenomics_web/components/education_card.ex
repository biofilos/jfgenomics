defmodule JfgenomicsWeb.EducationCard do
  @moduledoc """
  Card component for an education entry: the degree title and area,
  the school, and a footer with the degree's representative publication
  plus a link to it.
  """
  use Phoenix.Component

  import JfgenomicsWeb.Card
  import JfgenomicsWeb.ExtLink

  @doc """
  Renders an education card.

  ## Attributes
  - `title` - degree name, e.g. "Doctor of Philosophy" (required)
  - `school` - institution name, e.g. "Vanderbilt University" (required)
  - `area` - field of study, e.g. "Biological Sciences" (required)
  - `publication` - representative publication citation; when `nil`,
    the publication footer is omitted
  - `pub_link` - external URL for the publication (required)
  - `class` - optional additional CSS classes

  ## Examples

      <.education_card
        title="Master of Science"
        school="University of Wyoming"
        area="Molecular Biology"
        publication="Ortiz, J. F., et al. (2013). Rapid Evolutionary Dynamics..."
        pub_link="https://doi.org/10.1093/gbe/evt026"
      />
  """
  attr :title, :string, required: true
  attr :school, :string, required: true
  attr :area, :string, required: true
  attr :publication, :string, default: nil
  attr :pub_link, :string, required: true
  attr :class, :string, default: ""

  def education_card(assigns) do
    ~H"""
    <.card class={["flex flex-col gap-4", @class]}>
      <header>
        <h3 class="text-xl font-semibold leading-tight">{@title}</h3>
        <p class="text-base-content/70">{@area}</p>
      </header>
      <p class="font-medium text-base-content/80">
        {@school}
      </p>
      <div :if={@publication} class="mt-auto rounded-lg border border-base-300 bg-base-200/60 p-4">
        <p class="text-sm leading-relaxed text-base-content/80">{@publication}</p>
        <.ext_link
          href={@pub_link}
          class="mt-2 inline-flex items-center gap-1 text-sm font-medium link link-primary"
        >
          Read publication
        </.ext_link>
      </div>
    </.card>
    """
  end
end
