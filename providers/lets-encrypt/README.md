# Let's Encrypt

Gets a site's HTTPS certificate from [Let's Encrypt](https://letsencrypt.org) while the site runs, and renews it before it expires. `kscript serve` answers HTTPS itself, so the site needs no certbot, nginx or restart: the certificate is loaded as soon as it is written.

```sh
kscript provider add lets-encrypt
```

## Use it in an environment

```kscript
import KScript.Run

/// The live shop, answering HTTPS on its own.
environment production {
  fn build(setup: Setup) => $setup
    ->run(as: site, port: 80)
    ->provide([LetsEncrypt(email: 'ops@example.com', domains: ['example.com', 'www.example.com'])])
}
```

Then name the files it writes in `kscript.json`, and turn on HTTPS on port 443:

```json
{
  "serve": {
    "https": {
      "port": 443,
      "cert": ".kscript/certificates/fullchain.pem",
      "key": ".kscript/certificates/privkey.pem",
      "redirect": true
    }
  }
}
```

When the site starts, kscript serve answers HTTPS with a stand-in certificate while the provider gets the real one, then loads it with no restart. After that, the provider looks again every day and renews the certificate once it is 30 days old. Let's Encrypt's certificates last 90 days.

## How it works

It is written in KScript, with the core's `key` type for the signed requests ACME uses:

1. The first time, it makes an account key (`@key()`), keeps it in `.kscript/certificates/account.pem` and registers it with Let's Encrypt.
2. It orders a certificate for the domains. For each one, it answers Let's Encrypt's HTTP-01 challenge with a file in the site's `.well-known/acme-challenge/` folder. kscript serve sends that folder over plain HTTP and never redirects it.
3. It makes the certificate's own key, sends a certificate request for the domains (`->csr()`), and writes `fullchain.pem` and `privkey.pem`.

So each domain must point at this site, and port 80 must reach it. The `deploying` hook stops `kscript deploy` early when the domains or email address are missing.

| Option | What it does |
| --- | --- |
| `email:` | Where Let's Encrypt sends notices, such as a certificate about to expire without being renewed |
| `domains:` | The domains the certificate is for. The first is its name |
| `staging` | Uses Let's Encrypt's staging service: certificates browsers don't trust, with much higher limits, for trying out a setup |
| `directory:` | Another ACME service's directory address, instead of Let's Encrypt's |
| `folder:` | Where the account key, the certificate and its key are kept (`.kscript/certificates`). It must outlive a deploy: on a server, put it on a volume |
| `site:` | The folder the challenge answers go in, when it isn't `serve.root` from `kscript.json` |
| `renew_after:` | How old a certificate gets before it is renewed (`30d`) |
| `wait:` | How long each challenge and the order may take (`2m`) |

A failure, such as a domain that doesn't point here yet, is written to the site's log. The site keeps running with the certificate it has, and the provider tries again the next day.
