#!/usr/bin/env bash
set -euo pipefail
umask 022

if (( $# != 2 )); then
  printf 'Usage: %s <official 4.1.0.4 zip> <new directory>\n' "$0" >&2
  exit 2
fi

template=$(cd -- "$(dirname -- "$0")" && pwd)
archive=$(realpath -- "$1")
destination=$(realpath -m -- "$2")
expected=cdef537f5a0a7e1b4ddbe16f589dd2e80b10150a09bfbe93ce76ef2d5c3218c0

printf '%s  %s\n' "$expected" "$archive" | sha256sum -c
mkdir -- "$destination"
python3 -m zipfile -e "$archive" "$destination"
test -f "$destination/upload/install/cli_install.php"
test -f "$destination/upload/system/storage/vendor/autoload.php"
install -m 0644 "$template/docker/config.php" "$destination/upload/config.php"
install -m 0644 "$template/docker/config.php" "$destination/upload/admin/config.php"
