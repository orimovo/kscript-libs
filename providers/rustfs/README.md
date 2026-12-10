# RustFS

Runs [RustFS](https://rustfs.com), an S3-compatible object store, beside a KScript project and points the project's bucket settings (`$config.storage.s3`) at it, so `@bucket()` from KScript.Storage reads and writes there with no settings of your own. RustFS takes MinIO's place: it speaks the same S3 API and has a web console, and it is maintained, where MinIO stopped publishing its images in 2025.

```sh
kscript provider add rustfs
```

```kscript
import KScript.Run

/// Development in Docker, with RustFS beside the app.
environment local(default) {
  fn build(setup: Setup) => $setup
    ->run(in: Docker(mount), as: site, port: 8080, reload)
    ->provide([RustFS(bucket: 'uploads')])
}
```

The project then keeps its files in the bucket:

```kscript
import KScript.Storage

$files = @bucket(create)    // makes the uploads bucket the first time
$files->write('avatars/ann.png', $upload.bytes)
```

In Docker it runs in its own container, keeps its objects in a volume, and the project starts once it answers. The S3 API is on port 9000 and the console on 9001 (`http://localhost:9001`, signing in with the key and secret). On this machine (`in: Host`) it is the RustFS, or MinIO, already running here, reached at localhost.

| Field | Default | What it sets |
| --- | --- | --- |
| `version` | `'1.0.7'` | The `rustfs/rustfs` image's version |
| `bucket` | `'uploads'` | The bucket `@bucket()` gives when no name is passed |
| `key` | `'kscript'` | The access key the project signs in with |
| `secret` | `'kscript-secret'` | Its secret: set a real one outside development, such as `@env('S3_SECRET')` |
| `port` | `9000` | The S3 API's port |
| `console` | `9001` | The web console's port |

On a server, the project reaches RustFS by its service name, so `->url(name, expires:)` signs addresses for `http://rustfs:9000`, which a browser can't open. Serve files through a route of the project there, or use a hosted S3 service for links people open directly.
