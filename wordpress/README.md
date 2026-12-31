# WordPress

Copy the [WordPress profile](../README.md#quick-start-and-new-projects) and run these commands from its Compose directory. Development uses the official WordPress 7.2 Apache image (`wordpress:7.2.0-php8.5-apache`, PHP 8.5.14) with WP-CLI and persists the installation in `wp_html` and MySQL in `db_data`. The release target uses the same base by default. Existing applications must rebuild and verify the image and review core compatibility before upgrading.

## Configure, install and stop

Copy `.env.example` to `.env.dev`. Set `WEB_PORT`, the DB name and user, and the paths to two separate DB password files and the salts JSON. Create those files in your [private directory](../README.md#quick-start-and-new-projects).

```bash
umask 077
private="$HOME/.config/example-wordpress"
mkdir -m 700 "$private"
openssl rand -hex 32 > "$private/db-password"
openssl rand -hex 32 > "$private/db-root-password"
python3 -c 'import json,secrets; print(json.dumps({f"{name}_{kind}":secrets.token_urlsafe(48) for name in ("AUTH","SECURE_AUTH","LOGGED_IN","NONCE") for kind in ("KEY","SALT")}))' > "$private/salts.json"
chmod 0444 "$private/"{db-password,db-root-password,salts.json}

d=(docker compose --env-file .env.dev -p example-dev -f compose.yaml -f compose.dev.yaml)
"${d[@]}" build web
"${d[@]}" up -d --wait
"${d[@]}" exec -T --user 33:33 web wp core version
```

Finish setup in the browser at `http://127.0.0.1:18081/wp-admin/install.php`, using your chosen port. For unattended setup, use `wp core install` with a private WP-CLI config file for the admin password. Stop the stack with `"${d[@]}" stop`. [WP-CLI core install](https://developer.wordpress.org/cli/commands/core/install/)

## Existing sites and package development

Choose a compatible `WORDPRESS_IMAGE` and MySQL version. Set the site's `WP_TABLE_PREFIX`, review custom `wp-config.php` settings and restore an approved copy of its database and uploads into separate local volumes. Use `wp search-replace --dry-run` to review URL changes before applying them. The official image initializes a fresh `wp_html` volume. An existing volume retains its core and config across image changes, so plan core updates separately.

Add a project-owned Compose override for the packages that you develop. Mount each directory you need, for example:

```yaml
services:
  web:
    volumes:
      - type: bind
        source: /absolute/path/to/wp-content/themes/my-theme
        target: /var/www/html/wp-content/themes/my-theme
        read_only: true
        bind:
          create_host_path: false
```

Use the same form for plugins under `/var/www/html/wp-content/plugins/`. Append `-f compose.content.yaml` to the development command if you saved the override under that name. Edit packages in your checkout and activate them through the admin UI or WP-CLI. If a project has its own test suite, use a separate env and project name and append `compose.test.yaml` after `compose.dev.yaml`. The test overlay disables automatic WP-Cron.

## Production

Build the static release from a reviewed Git revision of your `wp-content` tree. It takes the `themes/` and `plugins/` directories from that revision. Include approved production dependencies and built assets, or build them in the application's own pipeline.

```bash
export WEB_RELEASE_IMAGE=registry.example/team/wordpress:v1.2.3
./build-release.sh /absolute/path/to/wp-content SITE_GIT_REVISION
```

Set `WEB_RELEASE_IMAGE` to the release digest in `.env.prod` and configure the production DB, prefix, salts and loopback port. Use the base and production files:

```bash
p=(docker compose --env-file .env.prod -p example-prod -f compose.yaml -f compose.prod.yaml)
"${p[@]}" pull
"${p[@]}" up -d --wait
```

Restore the database and uploads for an existing site before switching ingress. Production persists MySQL and `wp_uploads` and serves core and packages from the read-only release image. Use one external scheduler to run `wp cron event run --due-now` as UID 33. Back up the database, uploads and salts together before upgrades.
