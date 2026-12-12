# Laravel

Copy the [Laravel profile](../README.md#quick-start-and-new-projects) and run these commands from its Compose directory. The profile uses Nginx, PHP-FPM and MySQL. Composer runs in `app`, and Node/npm run in `vite`.

## Configure and install

Copy `.env.example` to `.env.dev`. Set `APP_SOURCE` to the absolute path of the application checkout and use `id -u` and `id -g` for `DEV_UID` and `DEV_GID`. Match `APP_URL` to `WEB_PORT`. Generate two distinct DB passwords and an application key in your [private directory](../README.md#quick-start-and-new-projects), and point the three secret-file settings to them. Keep the original application key when restoring encrypted data.

```bash
umask 077
private="$HOME/.config/example-laravel"
mkdir -m 700 "$private"
openssl rand -hex 32 > "$private/db-password"
openssl rand -hex 32 > "$private/db-root-password"
{ printf 'base64:'; openssl rand -base64 32; } > "$private/app-key"
chmod 0444 "$private/"{db-password,db-root-password,app-key}
```

For a new project, create an empty `APP_SOURCE` directory. Run Composer's `create-project` for the official Laravel skeleton. Skip its creation hooks to provision MySQL explicitly here.

```bash
d=(docker compose --env-file .env.dev -p example-dev -f compose.yaml -f compose.dev.yaml)
"${d[@]}" build app
"${d[@]}" run --rm --no-deps -T app composer create-project --no-interaction --no-scripts laravel/laravel . '^13.0'
"${d[@]}" run --rm --no-deps -T app composer run-script post-root-package-install
"${d[@]}" run --rm --no-deps -T app composer install
```

For an existing project, run `build app` and `composer install` against its checkout and lockfile. Match its PHP extensions, database and configuration. Use a separate local database and restore an approved copy when needed. The container reads the configured app key and DB password from files. The application needs `public/index.php` and writable `storage` and `bootstrap/cache`. Ensure `storage/app/public` exists before starting Nginx. If the project serves files through `public/storage`, use a relative link to `../storage/app/public`.

## Start, develop and stop

For Vite projects, install frontend dependencies using `npm ci` when the lockfile exists, or `npm install` to generate it. Keep the lockfile with the application.

```bash
"${d[@]}" --profile hmr run --rm --no-deps -T vite npm ci
"${d[@]}" --profile hmr run --rm --no-deps -T vite npm run build
"${d[@]}" up -d --wait db
"${d[@]}" run --rm --no-deps -T app php artisan migrate
"${d[@]}" up -d --wait web
```

Open `APP_URL`. For HMR, set Vite's browser origin and HMR client port to the loopback host and `HMR_PORT` and allow CORS for `APP_URL`. Start the service with `"${d[@]}" --profile hmr up -d vite`. After stopping it, remove any stale `public/hot` before using built assets. Start the queue worker and scheduler with `"${d[@]}" --profile jobs up -d worker scheduler` after preparing the queue schema. Stop the stack with `"${d[@]}" --profile hmr --profile jobs stop`. [Laravel Vite configuration](https://laravel.com/docs/13.x/vite)

## Project tests

Install the application's dev dependencies first. Use a separate `.env.test`, project name, MySQL volume and secrets. The overlay mounts source read-only and writes Laravel storage to tmpfs. Point any test runner cache that needs to write to `/tmp`.

```bash
t=(docker compose --env-file .env.test -p example-test -f compose.yaml -f compose.dev.yaml -f compose.test.yaml)
"${t[@]}" up -d --wait db
"${t[@]}" run --rm --no-deps -T app php artisan test
```

Run the application's test schema setup first if its suite expects one.

## Production

Build the FPM and Nginx images from a reviewed application Git revision. The existing release build uses an npm lockfile and expects generated assets in `public/build`. Adapt the asset stage in your project for a different frontend pipeline or an application without a frontend build.

```bash
export APP_RELEASE_IMAGE=registry.example/team/app:v1.2.3
export WEB_RELEASE_IMAGE=registry.example/team/web:v1.2.3
./build-release.sh /absolute/path/to/app APP_GIT_REVISION
```

On the server set both image digests, the app key, DB secret paths and URL in `.env.prod`. Use the production overlay with the base file. For a new environment:

```bash
p=(docker compose --env-file .env.prod -p example-prod -f compose.yaml -f compose.prod.yaml)
"${p[@]}" pull
"${p[@]}" up -d --wait db
"${p[@]}" run --rm --no-deps -T app php artisan migrate --force
"${p[@]}" up -d --wait web
"${p[@]}" --profile jobs up -d worker scheduler
```

Nginx listens on loopback for the host ingress. FPM and MySQL use the private network. Keep the database, `app_storage` and app key in your backup plan. Pause job writers and review schema and rollback compatibility when upgrading.
