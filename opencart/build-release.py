#!/usr/bin/env python3
"""Build a release from reviewed OpenCart application code and static assets."""

import argparse
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

APP_DIRS = {"admin", "catalog", "extension", "image", "system"}
APP_FILES = {"index.php", "cron.php", "error.html", "robots.txt"}
SENSITIVE = {".env", ".git", ".npmrc", "auth.json", "credentials.json", "secrets"}
BACKUP_SUFFIXES = (".sql", ".sql.gz", ".log", ".bak", ".dump", ".pem", ".key")


def copy_application(source, stage):
    def ignored(directory, names):
        inside = Path(directory).relative_to(source)
        skip = {
            name for name in names
            if name in SENSITIVE or name.startswith(".env.")
            or name.lower().endswith(BACKUP_SUFFIXES)
        }
        if inside == Path("admin"):
            skip.add("config.php")
        if inside == Path("system/storage"):
            skip.update(set(names) - {"vendor"})
        if inside == Path("image"):
            skip.add("cache")
        for name in set(names) - skip:
            entry = Path(directory) / name
            if entry.is_symlink() or not (entry.is_dir() or entry.is_file()):
                raise ValueError(f"Release source contains a link or special file: {entry}")
        return skip

    for name in sorted(APP_DIRS | APP_FILES):
        entry = source / name
        if entry.is_symlink():
            raise ValueError(f"Release source contains a link: {entry}")
        if name in APP_DIRS:
            shutil.copytree(entry, stage / name, ignore=ignored)
        elif entry.is_file():
            shutil.copy2(entry, stage / name)
        elif name == "index.php":
            raise ValueError("Supply the OpenCart upload directory.")
    for name in ("default.php", "admin.php"):
        config = stage / "system/config" / name
        content = config.read_text(encoding="utf-8").rstrip()
        if content.endswith("?>"):
            content = content[:-2].rstrip()
        config.write_text(content + "\n\n$_['error_display'] = false;\n$_['error_log'] = true;\n", encoding="utf-8")
    for directory in [stage, *stage.rglob("*")]:
        directory.chmod(0o755 if directory.is_dir() else 0o644)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="reviewed OpenCart upload directory")
    parser.add_argument("image", help="explicit tag for the resulting release")
    args = parser.parse_args()
    source = args.source.resolve(strict=True)
    template = Path(__file__).resolve().parent
    with TemporaryDirectory(prefix="opencart-release-") as work:
        stage = Path(work)
        copy_application(source, stage)
        subprocess.run(
            ["docker", "build", "--target", "release", "-f", str(template / "docker/php.Dockerfile"),
             "--build-context", f"app={stage}", "-t", args.image, str(template)],
            check=True,
        )
    subprocess.run(
        ["docker", "image", "inspect", "--format", "{{.Id}} {{.Architecture}} {{.Size}}", args.image],
        check=True,
    )


if __name__ == "__main__":
    main()
