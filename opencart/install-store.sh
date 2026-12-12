#!/usr/bin/env bash
set -euo pipefail

if (( $# < 5 )); then
  printf 'Usage: %s <admin user> <admin email> <admin password file> <compose args...>\n' "$0" >&2
  exit 2
fi

admin_user=$1
admin_email=$2
admin_password=$(realpath -- "$3")
shift 3
[[ -f $admin_password ]] || exit 2

compose=(docker compose "$@")
"${compose[@]}" up -d --wait db
"${compose[@]}" run --rm --no-deps -T --user 33:33 \
  -e "OC_ADMIN_USER=$admin_user" -e "OC_ADMIN_EMAIL=$admin_email" \
  -v "$admin_password:/run/secrets/oc_admin_password:ro" --entrypoint sh web -ec '
    umask 077
    scratch=$(mktemp -d)
    trap '\''rm -rf -- "$scratch"'\'' EXIT
    mkdir "$scratch/upload"
    cp -R /var/www/html/admin /var/www/html/install /var/www/html/system "$scratch/upload/"
    mkdir "$scratch/upload/image"
    : > "$scratch/upload/config.php"
    : > "$scratch/upload/admin/config.php"
    php /usr/local/share/opencart/install.php "$scratch/upload" /run/secrets/oc_admin_password
  '
