defmodule JfgenomicsWeb.CvHTML do
  @moduledoc """
  This module contains the CV page rendered by CvController.

  See the `cv_html` directory for templates.
  """
  use JfgenomicsWeb, :html

  embed_templates "cv_html/*"
end
