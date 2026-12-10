# Mailpit

Runs [Mailpit](https://mailpit.axllent.org) beside a KScript project and sends the project's mail (`$config.mail`) to it. Every message `@send_mail` sends lands in Mailpit's inbox at http://localhost:8025, and none reaches a real address: use it while you build, not in production.

```sh
kscript provider add mailpit
```

```kscript
import KScript.Run

/// Development in Docker, with every email caught by Mailpit.
environment local(default) {
  fn build(setup: Setup) => $setup
    ->run(in: Docker(mount), as: site, port: 8080, reload)
    ->provide([Mailpit(from: 'The Shop <hello@example.com>')])
}
```

In Docker it runs in its own container and the project starts once it answers. On this machine (`in: Host`) it is the Mailpit already running here, reached at localhost.

| Field | Default | What it sets |
| --- | --- | --- |
| `version` | `'v1.27'` | The image's version |
| `port` | `1025` | The port it takes mail on (SMTP) |
| `inbox_port` | `8025` | The port its inbox is on, in a browser |
| `from` | none | Who mail comes from unless `@send_mail` says |
| `keep` | `500` | The most messages it keeps: the oldest go first |
