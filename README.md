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
