# OpenMetadata Container Stack (with Docs)

This repository packages a local OpenMetadata stack that:

- builds a custom `openmetadata/server` image with the official [open-metadata/docs](https://github.com/open-metadata/docs) repository baked into `/opt/openmetadata/docs` for offline access or customization,
- provisions the runtime dependencies (MySQL, Elasticsearch, Airflow-based ingestion) via `docker compose`, and
- exposes the UI on `http://localhost:8585`.

## Prerequisites

- Docker Engine 24+ and Docker Compose V2
- ~8 GB of RAM available for containers (Elasticsearch is memory hungry)

## Quick start

1. Copy the sample environment file and adjust anything you need (versions, ports, passwords, doc fork, etc.):

   ```bash
   cp .env.example .env
   ```

2. Build the custom OpenMetadata image (this step also clones the docs repo) and start the stack:

   ```bash
   docker compose up --build -d
   ```

3. Visit the services:

   - OpenMetadata UI: [http://localhost:8585](http://localhost:8585) (default admin credentials are created during bootstrap)
   - Airflow UI for ingestion: [http://localhost:8080](http://localhost:8080) using `admin` / `admin`

4. Tear everything down (including the volumes) when you are done:

   ```bash
   docker compose down -v
   ```

## Docs inclusion

- The Dockerfile performs a shallow clone of the docs repository (defaults to the `main` branch of `https://github.com/open-metadata/docs.git`) into `/opt/openmetadata/docs` inside the custom image.
- Adjust `.env` to point `DOCS_REPO`, `DOCS_REF`, or `DOCS_PATH` at your fork/branch if you want to test documentation updates inside the container.
- To inspect or build the docs in the running container, exec into either the migration or server container, e.g.:

  ```bash
  docker exec -it openmetadata_server bash
  ls /opt/openmetadata/docs
  ```

## Services defined in `docker-compose.yml`

- `mysql` (`openmetadata/db`): ships the metadata + airflow schemas used by OpenMetadata. Data persists in the `mysql-data` named volume.
- `elasticsearch`: backing search index.
- `execute-migrate-all`: runs the OpenMetadata migrations once and exits before the main server starts.
- `openmetadata`: the custom server image that bundles the docs repo.
- `ingestion` (`openmetadata/ingestion`): Airflow instance that schedules and runs metadata ingestion pipelines.

All services share the `openmetadata` bridge network, making host overrides inside `conf/openmetadata.yaml` unnecessary.

## Useful compose commands

| Action | Command |
| --- | --- |
| Follow logs | `docker compose logs -f openmetadata` |
| Rebuild after doc changes | `docker compose build openmetadata` |
| Run migrations manually | `docker compose run --rm execute-migrate-all` |

## Next steps

- Point `DOCS_REPO` / `DOCS_REF` to your own docs fork to validate documentation changes together with metadata changes.
- Configure authentication providers, SMTP, or external secrets in the `.env` file – the environment variables are already wired inside the compose file.
