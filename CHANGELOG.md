# Changelog

## Unreleased

- Security maintenance (2026-12-20): pin Laravel and OpenCart to PHP 8.5.14, retaining their existing FPM/Apache variants. WordPress 7.1.5 still resolves to PHP 8.5.13 after pulling its official image; a compatible security-fixed base is pending. Do not release v0.1.1 until the remaining profile is verified.

- Prepare Laravel, WordPress and OpenCart in one source repository with a documented single-profile project workflow.
- Remove the synthetic Laravel application, WordPress packages, OpenCart extension and demo requests from the template distribution. Keep the development, test and production overlays for project-owned code.
- Start WordPress development with the standard installation and persistent volumes. If an existing project used `WP_CONTENT_SOURCE`, `WP_THEME` or `WP_PLUGIN`, move its package mounts to a project-local Compose override as shown in the [WordPress guide](wordpress/README.md).
- Record configuration validation and release boundaries. OpenCart 4.1.0.4 public deployment remains blocked.

## Versioning

Consider `v0.1.0` as the first template tag after final acceptance. The tag identifies a repository revision shared by the three profiles. A major version is reserved for a stable, explicitly accepted contract. During 0.x, describe breaking changes and upgrade steps in this file. Keep installed projects on their reviewed template revision and adopt changes individually.

PHP, MySQL and helper images are pinned by tags or tag plus digest. Framework and CMS versions come from application lockfiles, the WordPress image or the checked OpenCart release ZIP. Application release manifests should record the source and template revisions, image digests and platform, dependency locks and rollback compatibility.
