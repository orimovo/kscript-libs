# KScript libraries

Public libraries and providers for [KScript](https://github.com/orimovo/kscript). Install any of them by name from a KScript project.

```sh
kscript lib add isolink-connect
```

A bare name searches every repository in KScript's [library-sources.json](https://github.com/orimovo/kscript/blob/master/library-sources.json), which lists this one, so a library here needs no `kscript repo add`. Install by name, and write library names in docs and examples, not this repository's path: if a library moves, only that list changes.

## Layout

Each library lives in its own folder, with its tests and examples kept beside it but outside the folder that gets installed.

| Folder | What it holds |
| --- | --- |
| `libraries/<name>/` | The library itself: its `kscript.json` (name, `library.version`, `library.entry`, runtime packages), README and source. This folder is what `kscript lib add` installs. |
| `providers/<name>/` | Providers for KScript run environments: `<name>.kscript`, a README and a `VERSION` file holding its version. |
| `tests/<name>/` | The library's tests. Run them with `kscript test tests/<name>`. |
| `examples/<name>/` | Runnable examples. |
| `.github/workflows/<name>.yml` | The library's CI. |

## Versions

Every library and provider here has its own versions, released as tags with its name in front: `docker/v1.2.0`, `isolink-connect/v0.3.0`. `kscript lib add isolink-connect` installs a library's newest release, and `kscript provider add docker` a provider's; put a version after the name, such as `docker@1.2.0` (or `docker@1` for the newest 1.x), to install another. The project's `kscript.json` records the version and the commit it was tagged at, `kscript lib restore` and `kscript provider restore` reinstall that commit, and `kscript lib update` and `kscript provider update` move to a newer release.

To release a change, raise the version in the same pull request: a provider's `VERSION` file, or `library.version` in a library's `kscript.json`. Follow [semantic versioning](https://semver.org): the first number for a change that breaks projects using it, the second for a new feature, the third for a fix. When the pull request lands on `main`, the Release workflow tags that commit `<name>/v<version>`. A pull request that changes something already released without raising its version gets a warning. Tags are never moved or reused.

## Libraries

| Library | What it does | Runtime packages |
| --- | --- | --- |
| [`isolink-connect`](libraries/isolink-connect/README.md) | Opens an Isolink desktop session and works with spaces and records | `KScript.Net` |

## Providers

Providers set up where a KScript project runs and what runs beside it, for [run environments](https://github.com/orimovo/kscript/blob/HEAD/docs/environments.md). Install one by name with `kscript provider add`: it goes into the project's `providers/` folder, where every environment can use it with no import. This repository is KScript's `kscript` provider namespace, so `docker` and `kscript/docker` name the same provider.

```sh
kscript provider add docker
```

| Provider | What it does |
| --- | --- |
| [`backups`](providers/backups/README.md) | Backs up the database before each `kscript deploy` and on a schedule, keeping the newest few, with a copy in an S3 bucket if you like |
| [`caddy`](providers/caddy/README.md) | Caddy in front of the project on ports 80 and 443, with HTTPS certificates it gets and renews itself |
| [`docker`](providers/docker/README.md) | Runs the project in Docker with the services the other providers describe, from a Dockerfile and compose.yaml it writes each time it starts |
| [`fly`](providers/fly/README.md) | Deploys the project to Fly.io, building its image on Fly's builders: `kscript deploy` |
| [`kubernetes`](providers/kubernetes/README.md) | Deploys the project to a Kubernetes cluster, with a Deployment, Service and Ingress made from the environment: `kscript deploy` |
| [`lets-encrypt`](providers/lets-encrypt/README.md) | Gets the site's HTTPS certificate from Let's Encrypt while it runs, and renews it, with no restart |
| [`mailpit`](providers/mailpit/README.md) | Mailpit beside the project, catching every email it sends in an inbox at localhost:8025 |
| [`mariadb`](providers/mariadb/README.md) | MariaDB beside the project, with the main database connection pointed at it |
| [`meilisearch`](providers/meilisearch/README.md) | Meilisearch beside the project, with searchable models and `@search()` indexes kept in it |
| [`mysql`](providers/mysql/README.md) | MySQL beside the project, with the main database connection pointed at it |
| [`nginx`](providers/nginx/README.md) | nginx in front of the project, serving folders of files itself and passing the rest to the project |
| [`postgres`](providers/postgres/README.md) | PostgreSQL beside the project, with the main database connection pointed at it |
| [`redis`](providers/redis/README.md) | Redis beside the project, with the cache, the queue and the sessions moved to it |
| [`rustfs`](providers/rustfs/README.md) | RustFS (an S3-compatible store that stands in for MinIO) beside the project, with the project's bucket settings pointed at it |
| [`server`](providers/server/README.md) | Deploys the project to any machine with Docker, over SSH: `kscript deploy` |
| [`systemd`](providers/systemd/README.md) | Deploys the project to a Linux machine without Docker, over SSH, as a systemd service: `kscript deploy` |
| [`valkey`](providers/valkey/README.md) | Valkey beside the project, with the cache, the queue and the sessions moved to it |
