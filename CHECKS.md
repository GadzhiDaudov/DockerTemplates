# Configuration checks

From the repository root, validate the overlays with placeholder values. These commands start no containers.

```bash
set -e
git diff --check
git diff --cached --check

export APP_RELEASE_IMAGE=example/laravel-app:check
export WEB_RELEASE_IMAGE=example/web:check
export OC_TEST_PORT=18083 OC_TEST_URL=http://127.0.0.1:18083/
for profile in laravel wordpress opencart; do
  (
    cd "$profile"
    c=(docker compose --env-file .env.example -p "check-$profile" -f compose.yaml)
    "${c[@]}" --profile '*' -f compose.dev.yaml config -q
    "${c[@]}" --profile '*' -f compose.dev.yaml -f compose.test.yaml config -q
    "${c[@]}" --profile '*' -f compose.prod.yaml config -q
  )
done
```

When changing runtime behavior, follow the relevant profile guide using a separate Compose project, env and volumes. Check one HTTP response from the installed application. Use the application's own test suite for application changes. Review the intended publication paths with `git diff --name-status HEAD` before staging.
