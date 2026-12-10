# Systemd

Deploys a KScript project to a Linux machine without Docker, over SSH, as a systemd service. `kscript deploy` copies the project into a new release folder on the machine, installs the kscript release the project pins, writes the service's unit, switches to the new release and waits for the environment's check. If the check doesn't pass in time, the release before comes back. There is no unit file or deploy script to keep in the project.

```sh
kscript provider add systemd
```

## Use it in an environment

```kscript
import KScript.Run

/// The live shop, on our own machine, behind its web front.
environment production {
  fn build(setup: Setup) => $setup
    ->run(in: Host, as: site, port: 8080, restart: always)
    ->check(path: '/_health')
    ->deploy(to: Systemd(
      host: @env('DEPLOY_HOST'),
      key: @env('DEPLOY_SSH_KEY'),
      known_hosts: @env('DEPLOY_KNOWN_HOSTS'),
      folder: '/srv/shop',
      memory: '256M',
      secrets: ['KSCRIPT_SECRET'],
    ))
}
```

`@env()` reads the values from this machine's environment, so in CI they are the workflow's secrets and variables, and nothing is written to the project.

| Command | What it does |
| --- | --- |
| `kscript deploy` | Copies the project to `releases/<commit>` (`GITHUB_SHA`, else `git rev-parse HEAD`) as one compressed stream, installs kscript, writes the unit, restarts the service on the new release and waits for `->check()` |
| `kscript deploy --plan` | Lists those steps without doing them |
| `kscript deploy --rollback` | Switches back to the release before the live one |
| `kscript deploy --upload dist --to v/0.65.3` | Copies `dist/` to `v/0.65.3` in the deploy folder, replacing what was there in one step, then runs the `on_upload` scripts |

## Options

| Field | Default | What it sets |
| --- | --- | --- |
| `host` | none | The machine to deploy to |
| `user` | `'ubuntu'` | The user to sign in as: one that may use `sudo` without a password |
| `key` | this machine's own keys | The private key to sign in with, as text |
| `known_hosts` | trusted the first time, with a warning | The machine's host key, as `ssh-keyscan` prints it |
| `port` | `22` | The SSH port |
| `folder` | none | The folder on the machine the environment goes in, as a full path |
| `unit` | the environment's service name, else the project folder's name | The service's name: `systemctl status shop` |
| `run_as` | `'kscript'` | The system user the service runs as, made if it isn't there |
| `listen` | `'127.0.0.1'` | The address a site listens on: the machine itself, for a web front such as nginx or Caddy; `'0.0.0.0'` takes requests from anywhere |
| `kscript` | the project's pinned `"kscript"`, else the newest | The kscript release the service runs |
| `secrets` | `[]` | Variables made once on the machine, random, and kept there in `.secret`: the service reads them |
| `memory` | none | The most memory the service may use, such as `'256M'` |
| `keep` | `3` | How many releases the machine keeps for `--rollback` |
| `on_upload` | `[]` | Scripts in the project that run after `--upload`, with the deploy folder as `@cwd()` |
| `wait` | `60s` | How long the check may take to pass once the service starts |

## On the machine

The deploy folder holds `releases/` (the releases kept, each with its own unit and variables in `.kscript/systemd/`), `current` (a link to the live one), `kscript/<version>/` (the kscript each release runs), `.releases.history` (newest first), `.secret` and `data/`. The service runs as `run_as` and can write only to `data/`, where KScript keeps its storage, users and sessions, so they outlive every release. The check runs `curl` on the machine, against the setup's port and `->check()` path; without a check, the service running is enough.

A service the environment provides runs on the machine as its own package: `MySql` installs `mysql-server` with `apt-get` if it isn't there, and the service starts again if it comes up before it. Make the database and its user once yourself; a service with no package (an image only) stops `kscript deploy`. A Debian or Ubuntu machine with `curl`, `tar` and `sudo` is all it needs.
