# Kubernetes

Deploys a KScript project to a Kubernetes cluster. `kscript deploy` builds the project's image, pushes it to its registry, and applies a Deployment, a Service and (with a host) an Ingress made from the environment, with a Deployment and Service of their own for the services the other providers describe (`Postgres`, `MySql`). It then waits for the rollout, and undoes it if the new pods don't become ready. There are no manifests to keep in the project.

```sh
kscript provider add docker
kscript provider add kubernetes
```

`kscript deploy` runs `docker` and `kubectl`, so both must be installed where you deploy from.

## Use it in an environment

```kscript
import KScript.Run

/// The live shop, on our cluster.
environment production {
  fn build(setup: Setup) => $setup
    ->run(
      in: Docker(image: 'ghcr.io/acme/shop', read_only, memory: '256m'),
      as: site,
      port: 8080,
    )
    ->check(path: '/_health')
    ->deploy(to: Kubernetes(
      kubeconfig: @env('KUBECONFIG_TEXT'),
      namespace: 'shop',
      host: 'shop.example.com',
      tls_secret: 'shop-tls',
      registry: { user: @env('REGISTRY_USER'), token: @env('REGISTRY_TOKEN') },
      secrets: ['KSCRIPT_SECRET'],
    ))
}
```

`@env()` reads the values from this machine's environment, so in CI they are the workflow's secrets and nothing is written to the project.

| Command | What it does |
| --- | --- |
| `kscript deploy` | Builds the image, tags it with the commit (`GITHUB_SHA`, else `git rev-parse HEAD`), pushes it, applies the manifests and waits for the rollout |
| `kscript deploy --plan` | Lists those steps without doing them |
| `kscript deploy --rollback` | Goes back to the rollout before the live one (`kubectl rollout undo`) |

## Options

| Field | Default | What it sets |
| --- | --- | --- |
| `kubeconfig` | `KUBECONFIG`, else `~/.kube/config` | The cluster's kubeconfig, as text |
| `context` | the kubeconfig's current one | The kubeconfig context to use |
| `namespace` | `'default'` | The namespace the environment goes in, made if it isn't there |
| `name` | the environment's service name, else the project folder's name | The project's Deployment and Service |
| `replicas` | `2` | How many pods run the project |
| `host` | none | The host name an Ingress sends to the project; without one there is no Ingress |
| `ingress_class` | the cluster's default | The Ingress class, such as `'nginx'` or `'traefik'` |
| `tls_secret` | none | The TLS secret holding the host's certificate, such as one cert-manager keeps |
| `registry` | none | `{ user, token }` for the image's registry: this machine signs in to push, the cluster to pull |
| `secrets` | `[]` | Variables made once in the cluster, random, and kept in the Secret `<name>-secrets`: the pods read them |
| `memory` | Docker's `memory:` | Each pod's memory limit, such as `'256Mi'` (Docker's `'256m'` becomes `'256Mi'`) |
| `cpu` | none | Each pod's CPU limit, such as `'500m'` |
| `keep` | `3` | How many earlier rollouts the cluster keeps for `--rollback` |
| `wait` | `120s` | How long the rollout may take |

## In the cluster

The project's pods roll over one at a time, a new one ready before an old one stops, and `->check()` is their readiness and liveness probe. Each service a provider describes runs as one pod with a Service of its own name, so the project reaches `postgres` as it does in Docker, and its data is kept on a 1 GB volume claim, `<service>-data`, that outlives the pod. KScript's own data folder is the pod's own and goes with it: keep what must last in the database.

A cluster mounts no files from the project, so Docker's `files:`, and a service's (`Nginx`), stop `kscript deploy`: put them in the image, or deploy with `server`. Each deploy writes the manifests into `.kscript/kubernetes/manifests.json`, so you can read what was applied.
