<?php

declare(strict_types=1);

$base = rtrim((string)getenv('OC_BASE_URL'), '/') . '/';
$passwordPath = getenv('DB_PASSWORD_FILE');
$password = $passwordPath === false ? false : file_get_contents($passwordPath);
if (!filter_var($base, FILTER_VALIDATE_URL) || !in_array(parse_url($base, PHP_URL_SCHEME), ['http', 'https'], true)
    || $password === false || rtrim($password, "\r\n") === '') {
    throw new RuntimeException('OpenCart requires OC_BASE_URL and a readable DB password file.');
}

$admin = basename(dirname($_SERVER['SCRIPT_FILENAME'] ?? '')) === 'admin';
define('APPLICATION', $admin ? 'Admin' : 'Catalog');
define('HTTP_SERVER', $admin ? $base . 'admin/' : $base);
define('HTTP_CATALOG', $base);
define('DIR_OPENCART', '/var/www/html/');
define('DIR_APPLICATION', DIR_OPENCART . ($admin ? 'admin/' : 'catalog/'));
define('DIR_SYSTEM', DIR_OPENCART . 'system/');
define('DIR_EXTENSION', DIR_OPENCART . 'extension/');
define('DIR_IMAGE', DIR_OPENCART . 'image/');
define('DIR_STORAGE', '/var/www/storage/');
define('DIR_CATALOG', DIR_OPENCART . 'catalog/');
define('DIR_LANGUAGE', DIR_APPLICATION . 'language/');
define('DIR_TEMPLATE', DIR_APPLICATION . 'view/template/');
define('DIR_CONFIG', DIR_SYSTEM . 'config/');
define('DIR_CACHE', DIR_STORAGE . 'cache/');
define('DIR_DOWNLOAD', DIR_STORAGE . 'download/');
define('DIR_LOGS', DIR_STORAGE . 'logs/');
define('DIR_SESSION', DIR_STORAGE . 'session/');
define('DIR_UPLOAD', DIR_STORAGE . 'upload/');
define('DB_DRIVER', 'mysqli');
define('DB_HOSTNAME', (string)getenv('DB_HOST'));
define('DB_USERNAME', (string)getenv('DB_USERNAME'));
define('DB_PASSWORD', rtrim($password, "\r\n"));
define('DB_DATABASE', (string)getenv('DB_DATABASE'));
define('DB_PREFIX', (string)getenv('OC_DB_PREFIX'));
define('DB_PORT', (string)getenv('DB_PORT'));
define('CACHE_ENGINE', 'file');
define('OPENCART_SERVER', 'https://www.opencart.com/');

// Upstream's CLI cron does not pass through the web framework's vendor bootstrap.
if (PHP_SAPI === 'cli' && basename($_SERVER['SCRIPT_FILENAME'] ?? '') === 'cron.php') {
    require_once DIR_STORAGE . 'vendor/autoload.php';
}
