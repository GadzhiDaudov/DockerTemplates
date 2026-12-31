# DockerTemplates

Docker Compose profiles for Laravel, WordPress and OpenCart. Keep application code, dependencies and environment data in the application project.

| Profile | Runtime | Guide |
| --- | --- | --- |
| Laravel | PHP-FPM, Nginx, MySQL, Composer and optional Node/Vite | [Laravel](laravel/README.md) |
| WordPress | PHP/Apache, MySQL and WP-CLI | [WordPress](wordpress/README.md) |
| OpenCart | PHP/Apache and MySQL | [OpenCart](opencart/README.md) |

**OpenCart 4.1.0.4 — PUBLIC DEPLOYMENT BLOCKED.**

**WordPress runtime.** The published intermediate tag `v0.1.1` uses `wordpress:7.1.5-php8.5-apache` with PHP 8.5.13; keep that runtime off public deployments. The `v0.1.2` template targets the official `wordpress:7.2.0-php8.5-apache` image with PHP 8.5.14. The updated dev/test and release images passed isolated local smoke checks. Existing applications must rebuild and verify their own runtime and WordPress core compatibility before deployment.

## Quick start and new projects

Use Docker Engine with Docker Compose on Linux or Docker Desktop with Ubuntu WSL. Run the Bash examples from Linux. On Windows, keep the working checkout in the WSL filesystem. The Windows export is for file access.

Take the complete directory for one profile, including its dotfiles, Compose files, Docker build context and release helpers. For example, from a clean template checkout:

```bash
templates=/absolute/path/to/docker-templates
project="$HOME/projects/example"
mkdir -p "$project/infra"
cp -a "$templates/laravel/." "$project/infra/"
cd "$project/infra"
cp .env.example .env.dev
```

Use the selected guide to install an application or connect an existing checkout. Set a distinct Compose project name and free loopback ports for each environment. Keep real env files, backups and secret files outside Git. Store secret files in a private Linux directory (mode `0700`) with file permissions that let the designated container user read them, such as `0444` inside that directory.

## Development workflow

Use `compose.yaml` with `compose.dev.yaml` for local work. `docker compose … stop` stops services while retaining their data. `down` also removes the project containers and network. `down -v` deletes named project volumes.

## Test isolation and release profiles

Append `compose.test.yaml` after the development overlay when using the project's own tests. Use a separate project name, env, database and volumes. For a deployment, use `compose.yaml` with `compose.prod.yaml` and the application's reviewed release images and secrets. Verify the target platform and stage the release before changing ingress. Back up the database, persistent files and configuration together and retain compatible images for rollback.

See [configuration checks](CHECKS.md) and the [release history](CHANGELOG.md).

The original DockerTemplates source is under the [MIT License](LICENSE). See [third-party notices](THIRD-PARTY-NOTICES.md) for the terms of upstream components.
