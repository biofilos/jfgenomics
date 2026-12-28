defmodule JfgenomicsWeb.CvControllerTest do
  use JfgenomicsWeb.ConnCase

  test "GET /cv displays the rendered CV", %{conn: conn} do
    doc =
      conn
      |> get(~p"/cv")
      |> html_response(200)
      |> LazyHTML.from_document()

    assert LazyHTML.query(doc, "#cv-content h1") |> LazyHTML.text() =~ "Juan Felipe Ortiz"
    assert Enum.any?(LazyHTML.query(doc, ~s(a[href="/cv.md"])))
  end

  test "GET /cv.md downloads the Markdown CV", %{conn: conn} do
    conn = get(conn, ~p"/cv.md")

    body = response(conn, 200)
    assert body =~ "# Juan Felipe Ortiz"
    assert body =~ "### Education"
    assert get_resp_header(conn, "content-type") |> hd() =~ "text/markdown"

    assert get_resp_header(conn, "content-disposition") == [
             ~s(attachment; filename="juan_felipe_ortiz_cv.md")
           ]
  end
end
