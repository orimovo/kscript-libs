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
| `providers/<name>/` | Providers for KScript run environments. |
| `tests/<name>/` | The library's tests. Run them with `kscript test tests/<name>`. |
| `examples/<name>/` | Runnable examples. |
| `.github/workflows/<name>.yml` | The library's CI. |

## Libraries

| Library | What it does | Runtime packages |
| --- | --- | --- |
| [`isolink-connect`](libraries/isolink-connect/README.md) | Opens an Isolink desktop session and works with spaces and records | `KScript.Net` |

## Providers

Providers set up where a KScript project runs and what runs beside it, for [run environments](https://github.com/orimovo/kscript/blob/HEAD/docs/environments.md). Install one by name, like a library: it goes into the project's `providers/` folder, where every environment can use it with no import.

```sh
kscript lib add docker
```

| Provider | What it does |
| --- | --- |
| [`docker`](providers/docker/README.md) | Runs the project in Docker with the services the other providers describe, from a Dockerfile and compose.yaml it writes each time it starts |
| [`lets-encrypt`](providers/lets-encrypt/README.md) | Gets the site's HTTPS certificate from Let's Encrypt while it runs, and renews it, with no restart |
| [`mysql`](providers/mysql/README.md) | MySQL beside the project, with the main database connection pointed at it |
| [`nginx`](providers/nginx/README.md) | nginx in front of the project, serving folders of files itself and passing the rest to the project |
| [`postgres`](providers/postgres/README.md) | PostgreSQL beside the project, with the main database connection pointed at it |
| [`server`](providers/server/README.md) | Deploys the project to any machine with Docker, over SSH: `kscript deploy` |
