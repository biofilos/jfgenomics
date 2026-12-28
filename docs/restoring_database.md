# Restoring the database

The site does not use a database yet, so Ecto/Postgres startup was disabled to
keep the production image and ECS service lightweight (no RDS instance,
no `DATABASE_URL`, no connection pool). The Ecto code, dependencies, repo
module, and migrations directory were intentionally left in place.

Search the repo for `Database disabled` to find every change.

## What was disabled

| File | Change |
| --- | --- |
| `lib/jfgenomics/application.ex` | `Jfgenomics.Repo` removed from the supervision tree (commented out) |
| `config/runtime.exs` | Production `DATABASE_URL` requirement and `Jfgenomics.Repo` config commented out |
| `lib/jfgenomics_web/endpoint.ex` | Dev-only `Phoenix.Ecto.CheckRepoStatus` plug commented out |
| `mix.exs` | `test` alias no longer runs `ecto.create` / `ecto.migrate` |
| `test/test_helper.exs` | Ecto SQL sandbox mode commented out |
| `test/support/conn_case.ex`, `test/support/data_case.ex` | `setup_sandbox/1` calls commented out |

Everything else (`lib/jfgenomics/repo.ex`, `config/config.exs`'s `ecto_repos`,
`config/dev.exs`, `config/test.exs`, `priv/repo/migrations`,
`priv/repo/seeds.exs`, `Jfgenomics.Release`, `rel/overlays/bin/migrate`) is
untouched.

## How to bring it back

### 1. Provision PostgreSQL

Pick one:

- **Amazon RDS** (same account/region, `us-east-1`). The Fargate task runs in a
  public subnet with a public IP and no NAT gateway. Easiest is a publicly
  accessible RDS instance with `ssl: true`, restricted by security group to
  the Fargate task's security group. For a private RDS instance, add a NAT
  gateway or VPC endpoints to `infra/stacks/site_stack.py`.
- **External managed Postgres** (e.g. Neon, Supabase). Reachable from the
  public-subnet Fargate task; use the provided connection string with
  `?sslmode=require`.

Create a database (e.g. `jfgenomics_prod`) and a user with access to it.

### 2. Uncomment the disabled code

1. `lib/jfgenomics/application.ex` — add `Jfgenomics.Repo,` back to `children`.
2. `config/runtime.exs` — uncomment the `database_url`, `maybe_ipv6`, and
   `config :jfgenomics, Jfgenomics.Repo, ...` block.
   For RDS, enable `ssl: true` (see the commented line) and keep
   `ECTO_IPV6=true` if the database endpoint is IPv6-only.
3. `lib/jfgenomics_web/endpoint.ex` — uncomment
   `plug Phoenix.Ecto.CheckRepoStatus, otp_app: :jfgenomics` (dev convenience).
4. `mix.exs` — restore
   `test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"]`.
5. `test/test_helper.exs` — uncomment
   `Ecto.Adapters.SQL.Sandbox.mode(Jfgenomics.Repo, :manual)`.
6. `test/support/conn_case.ex` and `test/support/data_case.ex` — uncomment the
   `setup_sandbox(tags)` calls (and rename the `setup _tags` argument back to
   `tags`).

### 3. Configure the environment

In `infra/stacks/site_stack.py`, add to the Fargate container's `environment`
(or `secrets` with a Secrets Manager secret, for credentials):

- `DATABASE_URL` — e.g. `ecto://USER:PASS@HOST:5432/jfgenomics_prod`
  (store as a Secrets Manager/SSM secret, not plaintext)
- `POOL_SIZE` — optional, default `10`
- `ECTO_IPV6` — optional, `true` for IPv6 endpoints

Keep `PHX_SERVER`, `PHX_HOST`, `PORT`, and the generated `SECRET_KEY_BASE`.

### 4. Run migrations

The release already contains `Jfgenomics.Release.migrate/0` and the
`rel/overlays/bin/migrate` script. ECS has no built-in pre-deploy migration
hook, so pick one of:

- **From the running image** (recommended): run the release's `bin/migrate`
  command as a one-off task with the same environment variables, e.g.
  `docker run --rm --env-file .env PROD_IMAGE /app/bin/migrate`, or an ECS
  `run-task` using the same task definition/network config and a command
  override of `/app/bin/migrate`.
- **From your machine** with a tunnel/security-group rule to the database:
  `DATABASE_URL=... mix ecto.migrate`.
- **On boot** (only if migrations are safe to run concurrently): change the
  container start command to `/app/bin/migrate && /app/bin/server`.

### 5. Tests and deployment

- Locally: `mix ecto.create && mix ecto.migrate && mix test`
  (dev config uses local Postgres from `config/dev.exs`).
- Deploy with `npx cdk deploy JfgenomicsSiteStack` (or let GitHub Actions push a
  new image) after the env vars and secret are in place.
- Verify `/health` still returns 200 and check the ECS task logs for Repo startup
  errors.

### 6. When you no longer need it

Reverse the steps above (comment the same lines) and remove `DATABASE_URL`
from the Fargate container configuration. `infra/stacks/site_stack.py` has no
RDS resources yet, so nothing else needs to be torn down unless you added them.
