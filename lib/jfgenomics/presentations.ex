defmodule Jfgenomics.Presentations do
  @moduledoc """
  The oral and poster presentations shown on the Publications page.

  Each entry is a map with atom keys: `:title`, `:event`, `:place`,
  `:country`, and `:date` (human-readable month and year).
  """

  @behaviour Jfgenomics.Content

  @impl true
  def list do
    [
      %{
        title:
          "A Novel Homology-based Algorithm for Identifying Closely Spaced Clusters of Tandemly Duplicated Genes",
        event: "Quest for Orthologs 5",
        place: "Los Angeles",
        country: "USA",
        date: "July, 2018"
      },
      %{
        title: "Where did chromosome 19 got its gene clusters?",
        event: "SMBE Conference",
        place: "Yokohama",
        country: "Japan",
        date: "July, 2018"
      },
      %{
        title: "Quests and Adventures in Genomic Geography",
        event:
          "Three minutes thesis competition. Vanderbilt University, department of Biological Sciences",
        place: "Nashville",
        country: "USA",
        date: "May, 2017"
      }
    ]
  end
end
