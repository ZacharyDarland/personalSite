defmodule ZacharySite.Repo do
  use Ecto.Repo,
    otp_app: :zachary_site,
    adapter: Ecto.Adapters.Postgres
end
