# Changelog

## v0.1.2

- Prepare the repository for public distribution under the MIT license for the original infrastructure source. Use a neutral example source path for OpenCart and ignore local dependency credentials and database files.
- Update the official WordPress base to `wordpress:7.2.0-php8.5-apache` (PHP 8.5.14) for `v0.1.2`. The PHP 8.5.13 deployment restriction remains applicable to the previous runtime. On 2026-12-31, the pulled base (`linux/amd64`, digest `sha256:3c32072a5633d6bb7ecaa3ed81f55c340c591523ea72622e53a1c8ab9b4f0f07`) and both dev/test and release images passed targeted runtime checks against MySQL 9.7.4.1 and WP-CLI 3.0.0, including fresh synthetic installations and HTTP 200 on the front page. Existing application upgrades and deployment remain separate acceptance steps.

## v0.1.1

- Published as an intermediate Git tag. Laravel and OpenCart target PHP 8.5.14 with their existing FPM and Apache variants. WordPress 7.1.5 uses PHP 8.5.13 and remains blocked for public deployment.

## v0.1.0

- Prepare Laravel, WordPress and OpenCart in one source repository with a documented single-profile project workflow.
- Remove the synthetic Laravel application, WordPress packages, OpenCart extension and demo requests from the template distribution. Keep the development, test and production overlays for project-owned code.
- Start WordPress development with the standard installation and persistent volumes. If an existing project used `WP_CONTENT_SOURCE`, `WP_THEME` or `WP_PLUGIN`, move its package mounts to a project-local Compose override as shown in the [WordPress guide](wordpress/README.md).
- Record configuration validation and release boundaries. OpenCart 4.1.0.4 public deployment remains blocked.

## Versioning

`v0.1.0` is the initial template tag. Each tag identifies a repository revision shared by the three profiles. A major version is reserved for a stable, explicitly accepted contract. During 0.x, describe breaking changes and upgrade steps in this file. Keep installed projects on their reviewed template revision and adopt changes individually.

PHP, MySQL and helper images are pinned by tags or tag plus digest. Framework and CMS versions come from application lockfiles, the WordPress image or the checked OpenCart release ZIP. Application release manifests should record the source and template revisions, image digests and platform, dependency locks and rollback compatibility.
