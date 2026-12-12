# OpenCart

**OpenCart 4.1.0.4 — PUBLIC DEPLOYMENT BLOCKED.** The release overlay is available for private staging. [Official OpenCart release](https://github.com/opencart/opencart/releases/tag/4.1.0.4)

Copy the [OpenCart profile](../README.md#quick-start-and-new-projects) and run these commands from its Compose directory. Apache/PHP serves the application and MySQL runs in the project network.

## Configure and install

Download the official `opencart-4.1.0.4.zip`. Prepare a new source directory. The helper verifies the official archive checksum and installs the container configs.

```bash
shop="$HOME/projects/example-shop"
./prepare-source.sh /absolute/path/to/opencart-4.1.0.4.zip "$shop"

umask 077
private="$HOME/.config/example-opencart"
mkdir -m 700 "$private"
openssl rand -hex 32 > "$private/db-password"
openssl rand -hex 32 > "$private/db-root-password"
openssl rand -hex 9 > "$private/admin-password"
chmod 0444 "$private/"{db-password,db-root-password,admin-password}
```

Copy `.env.example` to `.env.dev`. Set `APP_SOURCE` to the absolute path of `$shop/upload`. Set both DB secret paths and match `OC_BASE_URL` to the published loopback `WEB_PORT`. Choose the DB prefix before the first installation. The existing wrapper invokes the upstream CLI installer in an empty database.

```bash
d=(--env-file .env.dev -p example-dev -f compose.yaml -f compose.dev.yaml)
docker compose "${d[@]}" build web
./install-store.sh localadmin dev@example.test "$private/admin-password" "${d[@]}"
docker compose "${d[@]}" up -d --wait
```

Open `OC_BASE_URL` for the storefront and append `admin/` for the dashboard. Store the administrator password securely and remove the temporary file. Stop with `docker compose "${d[@]}" stop`.

## Existing stores and extension development

Use a compatible `upload/` checkout and preserve its original configs before adapting `config.php` and `admin/config.php` to the container settings in `docker/config.php`. Review the project's PHP extensions, core, DB prefix, third-party packages and storage paths. Use a separate project and volumes and import a compatible database into the empty DB service. Restore approved media to `image/catalog` and persistent files to `/var/www/storage`. For a new installation that needs the bundled sample images, the following copies them into its empty catalog volume:

```bash
tar -C "$shop/upload/image/catalog" -cf - . |
  docker compose "${d[@]}" exec -T --user 33:33 web tar -C /var/www/html/image/catalog -xf -
```

Edit themes and extensions in your checkout. The container mounts source read-only, writes catalog and private storage to volumes, and uses tmpfs for image cache. Install source packages through your project's packaging workflow and enable them in OpenCart. For project tests, use a separate Compose project and database, append `compose.test.yaml`, and set the matching `OC_TEST_URL` and `OC_TEST_PORT`.

## Release overlay

Build an image from a reviewed `upload/` tree with its required production dependencies. The release helper excludes the installer and runtime data and installs the container configs.

```bash
./build-release.py /absolute/path/to/shop/upload registry.example/team/opencart:v1.0.0
p=(docker compose --env-file .env.prod -p example-prod -f compose.yaml -f compose.prod.yaml)
"${p[@]}" config -q
"${p[@]}" up -d --wait db
```

Set the `WEB_RELEASE_IMAGE` digest, URL, DB prefix and private secret paths in `.env.prod`. For private staging, import the schema from the same application version, restore media and required private files, and set `config_error_display=0` for each store while retaining error logging. Then start web with `"${p[@]}" up -d --wait web`. Apache binds to loopback and uses a read-only root filesystem. Keep database, persistent files, configuration and compatible image digests for rollback.
