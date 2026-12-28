defmodule JfgenomicsWeb.CvController do
  use JfgenomicsWeb, :controller

  alias Jfgenomics.Cv

  def show(conn, _params) do
    cv_html = Earmark.as_html!(Cv.make(), escape: true)

    render(conn, :show,
      page_title: "CV",
      meta_description: "Curriculum vitae of Juan Felipe Ortiz.",
      cv_html: cv_html
    )
  end

  def markdown(conn, _params) do
    conn
    |> put_resp_content_type("text/markdown")
    |> put_resp_header("content-disposition", ~s(attachment; filename="juan_felipe_ortiz_cv.md"))
    |> send_resp(200, Cv.make())
  end
end
