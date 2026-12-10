# Backups

Backs up the project's database before each `kscript deploy`, and on a schedule while it runs, keeping the newest few. It works with the `postgres`, `mysql` and `mariadb` providers, and dumps with the database's own image, so the dump tool always matches the server's version. Each backup is a gzipped SQL file in a folder: in the deploy folder on a server, in the project when it runs here. It can copy the folder to an S3 bucket as well.

```sh
kscript provider add backups
```

## Use it in an environment

Put `Backups` after the database it backs up:

```kscript
import KScript.Run

/// The live shop, with PostgreSQL backed up every day and before each deploy.
environment production {
  fn build(setup: Setup) => $setup
    ->run(in: Docker(image: 'ghcr.io/acme/shop'), as: site, port: 8080)
    ->provide([
      Postgres(database: 'shop', password: @env('DATABASE_PASSWORD')),
      Backups(keep: 14),
    ])
    ->deploy(to: Server(host: @env('DEPLOY_HOST'), folder: '/opt/shop'))
}
```

`kscript deploy` then dumps the database that is running on the server into `/opt/shop/backups` before it swaps anything. If the dump fails, the deploy stops and nothing is deployed. On the first deploy, with nothing running yet, it says so and carries on. While the project runs, a `backups` service beside the database makes one more every day. Once there are more than `keep`, the oldest go.

| Field | Default | What it sets |
| --- | --- | --- |
| `keep` | `7` | How many backups are kept: the oldest go once there are more |
| `scheduled` | `true` | Makes backups on a schedule while the project runs. `Backups(not scheduled)` makes them only before deploys |
| `every` | `1d` | How often a scheduled backup is made |
| `before_deploy` | `true` | Backs up before each `kscript deploy`. `Backups(not before_deploy)` leaves it to the schedule |
| `folder` | `'backups'` | The folder the backups go in: in the project here, in the deploy folder on a server |
| `database` | the one there is | Which database service to back up when the setup has more than one: `postgres`, `mysql` or `mariadb` |
| `bucket` | none | An S3 bucket that keeps a copy of the folder |
| `prefix` | `''` | The folder in the bucket |
| `region` | `'us-east-1'` | The bucket's region |
| `endpoint` | AWS | An S3-compatible service's address, such as Cloudflare R2's or a MinIO server's |
| `access_key`, `secret_key` | none | The keys that can write to the bucket |
| `copy_every` | `1m` | How often the folder is copied to the bucket |

A backup is named for when it was made, the database and why, so the names sort by time:

```text
backups/2026-12-10-030000-shop-scheduled.sql.gz
backups/2026-12-10-091512-shop-before-deploy.sql.gz
```

## Copying to S3

Give it a bucket and the keys, from environment variables so nothing secret is in the project:

```kscript
Backups(
  keep: 30,
  bucket: 'acme-backups',
  prefix: 'shop',
  region: 'eu-west-2',
  access_key: @env('BACKUP_ACCESS_KEY'),
  secret_key: @env('BACKUP_SECRET_KEY'),
)
```

A `backups-copy` service runs rclone, which syncs the folder to `acme-backups/shop` every minute. A backup the folder no longer keeps is removed from the bucket too, so the bucket holds the same `keep` backups. For another S3-compatible service, give its `endpoint:` as well, such as `'https://<account>.r2.cloudflarestorage.com'` with `region: 'auto'`.

## Restoring a backup

On the server, in the deploy folder, pipe a backup into the database's own client:

```sh
# PostgreSQL
gunzip -c backups/2026-12-10-091512-shop-before-deploy.sql.gz | docker compose --env-file .images exec -T postgres psql -U app -d shop
# MySQL (mariadb instead of mysql for MariaDB)
gunzip -c backups/2026-12-10-091512-shop-before-deploy.sql.gz | docker compose --env-file .images exec -T -e MYSQL_PWD="$PASSWORD" mysql mysql -u app shop
```

PostgreSQL backups drop each table before making it again, so a restore replaces what is there.

## Where it runs

The backup before a deploy needs a deploy provider that can run commands where it deploys: `Server` can. With another, `kscript deploy` says there is no backup and carries on. Scheduled backups need a runtime that runs services in containers, such as `Docker`. On this machine (`in: Host`) there are none.
