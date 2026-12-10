# MariaDb

Runs MariaDB beside a KScript project and points the project's main database connection (`$config.database.connections.main`) at it, with the `mysql` driver.

```sh
kscript provider add mariadb
```

```kscript
import KScript.Run

/// Development in Docker, with MariaDB beside the shop.
environment local(default) {
  fn build(setup: Setup) => $setup
    ->run(in: Docker(mount), as: site, port: 8080, reload)
    ->provide([MariaDb(database: 'shop')])
}
```

In Docker it runs in its own container, keeps its data in a volume, and the project starts once it answers. On this machine (`in: Host`) it is the MariaDB already running here, reached at localhost.

| Field | Default | What it sets |
| --- | --- | --- |
| `version` | `'11.4'` | The image's version |
| `database` | the project folder's name | The database the project uses (`my-shop` becomes `my_shop`) |
| `user` | `'app'` | The user the project connects as |
| `password` | `'secret'` | That user's password: set a real one outside development |
| `port` | `3306` | The port it listens on |
