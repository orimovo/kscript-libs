# Caddy

Runs [Caddy](https://caddyserver.com) in front of a KScript project, answering the internet on ports 80 and 443. Caddy gets each domain's HTTPS certificate from Let's Encrypt and renews it itself, sends plain HTTP on to HTTPS, and passes the requests to the project. Its certificates are kept in a volume, so they outlive a deploy.

```sh
kscript provider add caddy
```

## Use it in an environment

```kscript
import KScript.Run

/// The live shop, on its own server, answering HTTPS.
environment production {
  fn build(setup: Setup) => $setup
    ->run(
      in: Docker(image: 'ghcr.io/acme/shop', read_only),
      as: site,
      port: 8080,
      restart: unless_stopped,
    )
    ->provide([Caddy(domains: ['shop.example.com'], email: 'ops@example.com')])
    ->check(path: '/_health')
    ->deploy(to: Server(host: @env('DEPLOY_HOST'), folder: '/opt/shop'))
}
```

On a server, `kscript deploy` publishes Caddy's ports 80 and 443 on the server itself (it is a `public` service), while the project stays on the server's Docker network, reached only through Caddy. Each domain must point at the server before the first deploy, so Let's Encrypt can check it.

Without a `config` of its own, Caddy writes its Caddyfile into `.kscript/caddy/<name>.Caddyfile`: one site for the domains that serves each folder in `serve` (with a listing) and passes every other request to the project, by the name it runs under (`->run(name:)`, else `app`). A project that needs more (redirects, headers, several sites) gives its own Caddyfile as `config`.

Locally, `domains: ['localhost']` makes Caddy sign a certificate itself, for trying the setup out with `kscript run --env <name>`.

| Field | Default | What it sets |
| --- | --- | --- |
| `domains` | none | The domains Caddy answers for, each with its own certificate |
| `email` | none | Where the certificate authority sends notices, such as a certificate that couldn't be renewed |
| `staging` | `false` | Uses Let's Encrypt's staging service: certificates browsers don't trust, with much higher limits, for trying a setup |
| `name` | `'caddy'` | The service's name |
| `version` | `'2-alpine'` | The `caddy` image's version |
| `config` | one Caddy writes | The project's own Caddyfile |
| `serve` | `{}` | Folders Caddy serves itself, by address: `{ v: 'v' }` serves the folder `v` at `/v/` |
| `networks` | `[]` | Networks made outside the project that Caddy joins as well |
| `memory` | `'128m'` | The most memory Caddy may use |
| `public` | `true` | `not public` leaves 80 and 443 unpublished on a server, for a Caddy behind another front |

The `deploying` hook stops `kscript deploy` early when there is no domain, or one is empty (a variable that isn't set).
