# MySql

Runs MySQL beside a KScript project and points the project's main database connection (`$config.database.connections.main`) at it.

```sh
kscript provider add mysql
```

```kscript
import KScript.Run

/// Development in Docker, with MySQL beside the shop.
environment local(default) {
  fn build(setup: Setup) => $setup
    ->run(in: Docker(mount), as: site, port: 8080, reload)
    ->provide([MySql(database: 'shop')])
}
```

In Docker it runs in its own container, keeps its data in a volume, and the project starts once it answers. On this machine (`in: Host`) it is the MySQL already running here, reached at localhost.

| Field | Default | What it sets |
| --- | --- | --- |
| `version` | `'8.4'` | The image's version |
| `database` | the project folder's name | The database the project uses (`my-shop` becomes `my_shop`) |
| `user` | `'app'` | The user the project connects as |
| `password` | `'secret'` | That user's password: set a real one outside development |
| `port` | `3306` | The port it listens on |
