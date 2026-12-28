defmodule JfgenomicsWeb.HealthController do
  use JfgenomicsWeb, :controller

  def show(conn, _params) do
    send_resp(conn, :ok, "ok")
  end
end
