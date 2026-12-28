defmodule Jfgenomics.Cv do
  alias Jfgenomics.{Education, Experience, Publications, Awards, Presentations}

  @intro """
  Computational biologist with a PhD in Biological Sciences from Vanderbilt University and a decade of experience across evolutionary genomics, software engineering, and cloud infrastructure. In senior roles at biotechnology companies, software deployment ventures, and leading academic research institutions in Japan and Singapore, I have designed scalable AWS-based next-generation sequencing (NGS) workflows, built full-stack web applications for bioinformatics analysis, and developed comparative genomics algorithms for drug discovery. I combine expertise in multi-omics and evolutionary genomics with hands-on skills in Python, R, Elixir, Nextflow, and cloud-native DevOps to translate complex biological questions into robust software and testable hypotheses.
  """

  def process_exp(%{
        country: country,
        description: description,
        dates: dates,
        place: place,
        title: title
      }) do
    descriptions = Enum.map_join(description, "\n", &"- #{&1}")

    """
    #### #{title}. #{place}. #{country}. #{dates}

    #{descriptions}

    """
  end

  def process_list(title, module, fx) do
    lst = if is_atom(module), do: module.list(), else: module

    contents =
      Enum.map_join(lst, "\n", fx)
      |> String.trim()

    """
    ### #{title}

    #{contents}
    """
  end

  def experience() do
    process_list("Experience", Experience, &process_exp/1)
  end

  def process_edu(%{title: title, country: country, school: school, year: year, area: area}) do
    "- #{school}. #{country}. #{title} (#{area}). #{year}"
  end

  def education() do
    process_list("Education", Education, &process_edu/1)
  end

  def process_awa(%{name: name, institution: place, time: time}) do
    "- #{name}. #{place}. #{time}"
  end

  def awards() do
    process_list("Awards", Awards, &process_awa/1)
  end

  def process_pub(%{
        authors: authors,
        journal: journal,
        title: title,
        volume: volume,
        number: number,
        pages: pages
      }) do
    number = if number != "", do: "(#{number})", else: ""
    pages = if pages != "", do: ". #{pages}", else: ""
    paper_tag = "#{volume} #{number}#{pages}" |> String.trim()
    "- #{title}. #{authors}, #{journal} #{paper_tag}"
  end

  def publications() do
    pub_list = Publications.list() |> Enum.filter(& &1.for_cv)
    process_list("Publications", pub_list, &process_pub/1)
  end

  def process_pre(%{title: title, event: event, place: place, country: country, date: date}) do
    sep = if String.ends_with?(title, "?"), do: "", else: "."
    "- #{title}#{sep} #{event}. #{date} #{place}, #{country}"
  end

  def presentations() do
    process_list("Presentations", Presentations, &process_pre/1)
  end

  def make() do
    """
    # Juan Felipe Ortiz
    + 555 555-5555 | mail@example.com | https://juanfortiz.com

    #{education()}
    #{awards()}
    #{experience()}
    #{publications()}
    #{presentations()}
    """
  end
end
