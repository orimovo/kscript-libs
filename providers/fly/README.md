# Fly

Deploys a KScript project to [Fly.io](https://fly.io). `kscript deploy` writes the app's `fly.toml` from the environment, has Fly build the project's image from the Dockerfile the `docker` provider writes, rolls the new image out to the app's machines and waits for the environment's check. If the new machines don't pass it, the image that ran before comes back. There is no `fly.toml` or Dockerfile to keep in the project.

```sh
kscript provider add docker
kscript provider add fly
```

`kscript deploy` runs `flyctl`, so install it where you deploy from: on your machine, or in CI with `superfly/flyctl-actions/setup-flyctl`.

## Use it in an environment

```kscript
import KScript.Run

/// The live shop, on Fly in London.
environment production {
  fn build(setup: Setup) => $setup
    ->run(in: Docker, as: site, port: 8080)
    ->check(path: '/_health')
    ->deploy(to: Fly(
      app: 'acme-shop',
      region: 'lhr',
      token: @env('FLY_API_TOKEN'),
      volume: 'shop_data',
      secrets: ['KSCRIPT_SECRET'],
    ))
}
```

`@env()` reads the token from this machine's environment, so in CI it is the workflow's secret and nothing is written to the project. Make one with `fly tokens create deploy`.

| Command | What it does |
| --- | --- |
| `kscript deploy` | Makes the app (and its volume and secrets) if they aren't there, builds the image on Fly's builders, tagged with the commit (`GITHUB_SHA`, else `git rev-parse HEAD`), rolls it out and waits for `->check()` |
| `kscript deploy --plan` | Lists those steps without doing them |
| `kscript deploy --rollback` | Rolls out the image that ran before the live one again |

## Options

| Field | Default | What it sets |
| --- | --- | --- |
| `app` | the project folder's name | The Fly app's name, made on the first deploy |
| `org` | your personal organisation | The organisation a new app is made in |
| `region` | Fly's choice | The region the machines run in, such as `'lhr'` or `'iad'` |
| `token` | `FLY_API_TOKEN`, else your `fly auth login` | The deploy token, as text |
| `memory` | `'512mb'` | Each machine's memory |
| `cpus` | `1` | Each machine's shared CPUs |
| `machines` | `1` | How many machines keep running |
| `stop_when_idle` | `false` | Stops the machines when no requests come and starts one on the next, so an idle app costs nothing: `Fly(stop_when_idle)` |
| `https` | `true` | Sends plain HTTP requests on to HTTPS; `Fly(not https)` turns it off |
| `volume` | none | A Fly volume for KScript's data (storage, users, sessions), mounted at `/var/lib/kscript` and made on the first deploy |
| `volume_size` | `1` | The volume's size, in GB |
| `secrets` | `[]` | Variables made once on Fly, random, and kept there as secrets: the machines read them |
| `strategy` | `rolling` | How Fly swaps the machines: `rolling`, `immediate`, `bluegreen` or `canary` |
| `wait` | `120s` | How long the new machines may take to pass the check |

## What goes to Fly

Fly runs the project only. A database the environment provides (`Postgres`, `MySql`) has no place there, so `kscript deploy` stops and says so: make one of Fly's own (`fly postgres create`) and put its connection in `->config()` instead, from a secret. Docker's `files:` (project files mounted into the container) stop it too, because the image already holds the project.

The environment's variables and settings go into `fly.toml`'s `[env]`, and the site's port and `->check()` become its `[http_service]` and health check. Each deploy writes the files into `.kscript/fly/` and `.kscript/docker/`, so you can read what was sent.
