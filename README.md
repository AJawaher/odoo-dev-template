# odoo-dev-template

Reusable local development environment and CI workflow for every portfolio
Odoo module under [github.com/AJawaher](https://github.com/AJawaher).

**What it gives you**

- `docker-compose.yml` with `odoo:19.0` + `postgres:16`. PostgreSQL boots
  with `pg_stat_statements` preloaded and installed into `template1` so every
  new database has the extension available (required by
  [`pg_performance_monitor`](https://github.com/AJawaher/odoo-pg-performance)).
- `Makefile` with one-liners for the common workflow: start/stop, shell,
  install, test with coverage, lint.
- `.pre-commit-config.yaml` for `ruff`, `pylint-odoo`, `prettier`, `eslint`.
- `pyproject.toml` with shared `ruff` and `coverage` config.
- `.github/workflows/ci.yml` — a reusable workflow (`workflow_call`) that
  each module repo invokes to lint, install, and run its tests with
  coverage, against a real PostgreSQL service with `pg_stat_statements`.

## Requirements

- Docker (Engine ≥ 24) and `docker compose` v2.
- GNU `make`.
- Python 3.10+ (only needed locally if you want to run `pre-commit` outside
  the container).

## Quick start

```bash
cp .env.example .env
cp odoo.conf.example odoo.conf
make up
```

Odoo is served at <http://localhost:8069> (change `ODOO_PORT` in `.env` if
busy). Create a database from the UI, or let `make install` create one for
you.

Common tasks:

```bash
make install MODULE=my_module           # install/update on DB=devdb
make test    MODULE=my_module           # fresh DB, run tests, print coverage
make lint                               # pre-commit on everything
make shell                              # bash inside the odoo container
make psql    DB=devdb                   # psql inside the db container
make down                               # stop, keep data
make clean                              # stop, wipe volumes (destructive)
```

## Starting a new module repo from this template

1. Create a new empty GitHub repo `AJawaher/<repo-name>`.
2. Inside that repo, add the module folder at the root (e.g. `my_module/`)
   with the standard Odoo layout.
3. Copy these files from this template into the new repo:
   - `.pre-commit-config.yaml`
   - `.pylintrc-odoo`
   - `pyproject.toml`
   - `.gitignore`
4. Add a thin `.github/workflows/ci.yml` that delegates to the reusable
   workflow here:

   ```yaml
   name: CI
   on: [push, pull_request]
   jobs:
     ci:
       uses: AJawaher/odoo-dev-template/.github/workflows/ci.yml@19.0
       with:
         module: my_module
   ```

5. For local work, symlink or copy the module into this repo's `addons/`
   folder and use the `make` targets above. The template's `docker-compose`
   mounts `./addons` into `/mnt/extra-addons` so Odoo picks it up.

## Branches

- `19.0` — Odoo 19 setup (default).
- `20.0` — Odoo 20 setup; created once the first module ports to 20.

The `ODOO_VERSION` variable in `.env` switches the Odoo image tag. The CI
workflow accepts an `odoo-version` input for the same purpose.

## License

LGPL-3.0. See [LICENSE](./LICENSE) once added.
