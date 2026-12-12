#!/usr/bin/env bash
set -euo pipefail

if (( $# != 2 )); then
    printf 'Usage: %s APPLICATION_CHECKOUT GIT_REVISION\n' "$0" >&2
    exit 2
fi
: "${APP_RELEASE_IMAGE:?Set the application release image tag}"
: "${WEB_RELEASE_IMAGE:?Set the web release image tag}"
[[ "$APP_RELEASE_IMAGE" != "$WEB_RELEASE_IMAGE" ]] || {
    printf 'Use separate tags for app and web.\n' >&2
    exit 2
}
source_dir=$(realpath -- "$1")
revision=$2
docker_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/docker" && pwd)
repo_root=$(git -C "$source_dir" rev-parse --show-toplevel)
prefix=$(git -C "$source_dir" rev-parse --show-prefix)
tree=$(git -C "$source_dir" rev-parse --verify "${revision}^{tree}")
if [[ -n "$prefix" ]]; then
    tree=$(git -C "$source_dir" rev-parse --verify "$tree:${prefix%/}")
fi

export_dir=$(mktemp -d "${TMPDIR:-/tmp}/laravel-release.XXXXXXXX")
trap 'rm -rf -- "$export_dir"' EXIT
git -C "$repo_root" archive "$tree" | tar -xf - -C "$export_dir"
for needed in composer.json composer.lock package.json package-lock.json artisan public/index.php; do
    if [[ ! -f "$export_dir/$needed" ]]; then
        printf 'Missing release input: %s\n' "$needed" >&2
        exit 1
    fi
done

# Project secrets belong outside Git. Reject common accidental inputs before sending the source.
if [[ -n $(find "$export_dir" \( -name '.env' -o \( -name '.env.*' ! -name '.env.example' \) \
    -o -name '.secrets' -o -name 'auth.json' -o -name '*.key' -o -name '*.pem' \
    -o -name '*.sql' -o -name '*.sql.gz' \) -print -quit) ]] ||
   [[ -e "$export_dir/public/hot" || -e "$export_dir/public/build" || -e "$export_dir/bootstrap/cache/config.php" ||
      -e "$export_dir/vendor" || -e "$export_dir/node_modules" ]]; then
    printf 'Release tree contains credentials, data or generated output. Review the Git tree.\n' >&2
    exit 1
fi

args=(
    --load
    --file "$docker_dir/php.Dockerfile"
    --build-context "app_source=$export_dir"
    --build-arg PHP_IMAGE --build-arg COMPOSER_IMAGE
    --build-arg NODE_IMAGE --build-arg NGINX_IMAGE
    --label "org.opencontainers.image.revision=$revision"
)
printf 'Source tree: %s\n' "$tree"
sha256sum "$export_dir/composer.lock" "$export_dir/package-lock.json"
docker buildx build "${args[@]}" --target release --tag "$APP_RELEASE_IMAGE" "$docker_dir"
docker buildx build "${args[@]}" --target web --tag "$WEB_RELEASE_IMAGE" "$docker_dir"
docker image inspect "$APP_RELEASE_IMAGE" "$WEB_RELEASE_IMAGE" \
    --format '{{.Id}} {{.Os}}/{{.Architecture}} {{.Size}} {{json .RepoDigests}}'
