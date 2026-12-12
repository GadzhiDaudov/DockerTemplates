#!/usr/bin/env bash
set -euo pipefail

if (( $# != 2 )); then
    printf 'Usage: %s WP_CONTENT_CHECKOUT GIT_REVISION\n' "$0" >&2
    exit 2
fi
: "${WEB_RELEASE_IMAGE:?Set the WordPress release image tag}"
source_dir=$(realpath -- "$1")
revision=$2
docker_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/docker" && pwd)
repo_root=$(git -C "$source_dir" rev-parse --show-toplevel)
prefix=$(git -C "$source_dir" rev-parse --show-prefix)
tree=$(git -C "$repo_root" rev-parse --verify --end-of-options "$revision^{tree}")
if [[ -n "$prefix" ]]; then
    tree=$(git -C "$repo_root" rev-parse --verify "$tree:${prefix%/}")
fi

export_dir=$(mktemp -d "${TMPDIR:-/tmp}/wordpress-release.XXXXXXXX")
trap 'rm -rf -- "$export_dir"' EXIT
mkdir "$export_dir/themes" "$export_dir/plugins"
for subtree in themes plugins; do
    if git -C "$repo_root" cat-file -e "$tree:$subtree" 2>/dev/null; then
        git -C "$repo_root" archive "$tree:$subtree" | tar -xf - -C "$export_dir/$subtree"
    fi
done

if [[ -n $(find "$export_dir" \( -type l -o -name '.env' -o -name '.env.*' \
    -o -name 'auth.json' -o -name '.npmrc' -o -name '*.key' -o -name '*.pem' \) -print -quit) ]]; then
    printf 'Review the release tree for credentials and symlinks.\n' >&2
    exit 1
fi

printf 'WordPress content tree: %s\n' "$tree"
docker buildx build --load --file "$docker_dir/wordpress.Dockerfile" \
    --target release --build-context "site_content=$export_dir" \
    --build-arg WORDPRESS_IMAGE --label "org.opencontainers.image.revision=$revision" \
    --tag "$WEB_RELEASE_IMAGE" "$docker_dir"
docker image inspect "$WEB_RELEASE_IMAGE" --format '{{.Id}} {{.Os}}/{{.Architecture}} {{.Size}} {{json .RepoDigests}}'
