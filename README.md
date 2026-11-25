# zacharydarland.com

Calm, ultra-lean personal portfolio hub, **NimblePublisher** technical blog, and zero-login **Phoenix LiveView** tools built with Elixir, Phoenix 1.8, Tailwind CSS, and Postgres.

## Features

- **Living Portfolio Hub (`/`, `/projects`, `/now`):** Filterable ledger of live tools, 2-week bets, and archived experiments.
- **Git-Backed Blog (`/blog`, `/blog/:id`):** Compiled in-memory via `NimblePublisher` + `Makeup` syntax highlighting from `priv/posts/**/*.md`, with per-post `<link rel="canonical">` tags for safe company-blog cross-posting.
- **Zero-Login DNS & Email Hygiene Checker (`/tools/dns-check`):** LiveView tool using Erlang's built-in `:inet_res` to inspect `MX`, `SPF`, `DMARC`, and `CAA` records.
- **Postgres-Backed Newsletter:** `Field Notes` subscriber table (`subscribers`) with duplicate-safe inserts.
- **Machine-Readable Endpoints:** `/rss.xml`, `/sitemap.xml`, `/llms.txt`, and `/healthz`.

## Running Locally (Docker Compose — Zero Host Dependencies)

From this directory (`site/`):

```bash
docker compose up
```

Then open [http://localhost:4000](http://localhost:4000).

## Running Natively on Omarchy / Arch Linux (Optional)

If you prefer running `mix` directly on your host machine:

```bash
sudo pacman -S elixir erlang
docker compose up -d db
mix setup
mix phx.server
```

## Publishing a New Blog Post

1. Create a Markdown file at `priv/posts/YYYY/MM-DD-your-slug.md`:

   ```markdown
   %{
     title: "Your Post Title",
     tags: ~w(devops sysadmin),
     description: "One-sentence summary.",
     canonical_url: "https://zacharydarland.com/blog/your-slug",
     cross_post_target: "Company Blog"
   }
   ---
   Markdown body here...
   ```

2. Commit and push—Coolify/Docker builds the release and compiles the post directly into RAM.

## Production Deployment (Coolify / Docker)

The repository includes a release `Dockerfile` (`mix phx.gen.release --docker`). Set:
- `DATABASE_URL`
- `SECRET_KEY_BASE` (`mix phx.gen.secret`)
- `PHX_HOST=zacharydarland.com`
- `PHX_SERVER=true`

Point the Coolify healthcheck at `/healthz`.
