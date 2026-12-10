# Meilisearch

Runs Meilisearch beside a KScript project and points the project's search (`$config.search`) at it, so searchable models and `@search()` indexes live there, with Meilisearch's typo tolerance and ranking.

```sh
kscript provider add meilisearch
```

```kscript
import KScript.Run

/// Development in Docker, with Meilisearch beside the bookshop.
environment local(default) {
  fn build(setup: Setup) => $setup
    ->run(in: Docker(mount), as: site, port: 8080, reload)
    ->provide([Meilisearch])
}
```

In Docker it runs in its own container, keeps its indexes in a volume, and the project starts once it answers. On this machine (`in: Host`) it is the Meilisearch already running here, reached at localhost. Fill the indexes from the records already in the database with `kscript search import`.

| Field | Default | What it sets |
| --- | --- | --- |
| `version` | `'v1.60.0'` | The image's version |
| `port` | `7700` | The port it listens on |
| `key` | `'local-only-search-key'` | The master key it asks for and the project sends, at least 16 characters: set a real one outside development |
| `prefix` | none | Put in front of every index's name, so projects can share one server |
