<?php

// This file is part of the image. Credentials are Linux file secrets.
$readSecret = static function (string $variable): string {
    $path = getenv($variable);
    $value = $path && is_readable($path) ? file_get_contents($path) : false;

    if ($value === false || rtrim($value, "\r\n") === '') {
        throw new RuntimeException("Required WordPress secret is unavailable: $variable");
    }

    return rtrim($value, "\r\n");
};

define('DB_NAME', getenv('WORDPRESS_DB_NAME') ?: 'wordpress');
define('DB_USER', getenv('WORDPRESS_DB_USER') ?: 'wordpress');
define('DB_PASSWORD', $readSecret('WORDPRESS_DB_PASSWORD_FILE'));
define('DB_HOST', getenv('WORDPRESS_DB_HOST') ?: 'db:3306');
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

$salts = json_decode($readSecret('WORDPRESS_SALTS_FILE'), true, flags: JSON_THROW_ON_ERROR);
foreach (['AUTH_KEY', 'SECURE_AUTH_KEY', 'LOGGED_IN_KEY', 'NONCE_KEY',
    'AUTH_SALT', 'SECURE_AUTH_SALT', 'LOGGED_IN_SALT', 'NONCE_SALT'] as $name) {
    if (!is_string($salts[$name] ?? null) || strlen($salts[$name]) < 32) {
        throw new RuntimeException("Invalid WordPress salt: $name");
    }
    define($name, $salts[$name]);
}
unset($salts, $name, $readSecret);

$table_prefix = getenv('WORDPRESS_TABLE_PREFIX') ?: 'wp_';
define('WP_ENVIRONMENT_TYPE', getenv('WORDPRESS_ENVIRONMENT_TYPE') ?: 'production');
define('WP_DEBUG', WP_ENVIRONMENT_TYPE !== 'production' && getenv('WORDPRESS_DEBUG') === '1');
define('WP_DEBUG_DISPLAY', false);
define('DISABLE_WP_CRON', WP_ENVIRONMENT_TYPE === 'production' || getenv('WORDPRESS_DISABLE_CRON') === '1');
define('ALTERNATE_WP_CRON', !DISABLE_WP_CRON && getenv('WORDPRESS_ALTERNATE_CRON') === '1');

if (WP_ENVIRONMENT_TYPE === 'production') {
    define('DISALLOW_FILE_MODS', true);
    define('AUTOMATIC_UPDATER_DISABLED', true);
    define('DISALLOW_FILE_EDIT', true);
}

if (!defined('ABSPATH')) {
    define('ABSPATH', __DIR__ . '/');
}
require_once ABSPATH . 'wp-settings.php';
