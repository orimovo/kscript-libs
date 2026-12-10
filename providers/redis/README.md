# Redis

Runs Redis beside a KScript project, points the project's main redis connection (`$config.redis.connections.main`) at it, and moves the cache, the queue and the sessions there.

```sh
kscript provider add redis
```

```kscript
import KScript.Run

/// Development in Docker, with Redis beside the shop.
environment local(default) {
  fn build(setup: Setup) => $setup
    ->run(in: Docker(mount), as: site, port: 8080, reload)
    ->provide([Redis])
}
```

In Docker it runs in its own container (`redis-server --appendonly yes`, so queued jobs survive a restart), keeps its data in a volume, and the project starts once it answers. On this machine (`in: Host`) it is the Redis already running here, reached at localhost.

By default it sets the config's `cache.store`, `queue.default` and `auth.sessions` to `redis`, which win over `kscript.json` while the environment runs. Leave any out with `not`:

```kscript
->provide([Redis(not sessions)])
```

| Field | Default | What it sets |
| --- | --- | --- |
| `version` | `'8-alpine'` | The image's version (`redis`) |
| `port` | `6379` | The port it listens on |
| `password` | none | The password it asks for: only the project's own containers reach it, so set one when other machines can |
| `cache` | `true` | Keep `$cache`, `@cache()` and `@rate_limit()` in Redis |
| `queue` | `true` | Make it the default queue connection (tests still run jobs as they are dispatched) |
| `sessions` | `true` | Keep sessions, API tokens and reset tokens in Redis |

Needs a KScript with the redis stores (the release after 0.66).
