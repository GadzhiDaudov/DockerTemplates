<?php

declare(strict_types=1);

// The upstream installer writes its generated config into a disposable copy.
if (PHP_SAPI !== 'cli' || $argc !== 3) {
    fwrite(STDERR, "Usage: php install.php <temporary upload dir> <admin password file>\n");
    exit(2);
}

$source = $argv[1];
$adminPassword = rtrim((string)file_get_contents($argv[2]), "\r\n");
$databasePassword = rtrim((string)file_get_contents((string)getenv('DB_PASSWORD_FILE')), "\r\n");
$prefix = (string)getenv('OC_DB_PREFIX');
$url = rtrim((string)getenv('OC_BASE_URL'), '/') . '/';
if (!preg_match('/^[a-zA-Z0-9_]{1,24}$/D', $prefix) || !preg_match('/^[A-Za-z0-9]{12,20}$/D', $adminPassword)
    || $databasePassword === '' || !filter_var($url, FILTER_VALIDATE_URL)) {
    throw new RuntimeException('Invalid installation settings or credentials.');
}

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
$db = new mysqli((string)getenv('DB_HOST'), (string)getenv('DB_USERNAME'), $databasePassword, (string)getenv('DB_DATABASE'), (int)getenv('DB_PORT'));
$lock = 'oc-install-' . substr(hash('sha256', (string)getenv('DB_DATABASE')), 0, 40);
if ((int)$db->query("SELECT GET_LOCK('$lock', 0)")->fetch_row()[0] !== 1) {
    throw new RuntimeException('An installation is already in progress.');
}
if ($db->query('SHOW FULL TABLES')->num_rows !== 0) {
    throw new RuntimeException('Installation requires a dedicated empty database.');
}

$installer = $source . '/install/cli_install.php';
$_SERVER['argv'] = [
    $installer, 'install',
    '--username', (string)getenv('OC_ADMIN_USER'),
    '--email', (string)getenv('OC_ADMIN_EMAIL'),
    '--password', $adminPassword,
    '--http_server', $url,
    '--db_driver', 'mysqli',
    '--db_hostname', (string)getenv('DB_HOST'),
    '--db_username', (string)getenv('DB_USERNAME'),
    '--db_password', $databasePassword,
    '--db_database', (string)getenv('DB_DATABASE'),
    '--db_port', (string)getenv('DB_PORT'),
    '--db_prefix', $prefix,
];
require $installer;
$db->query("SELECT 1 FROM `{$prefix}store` LIMIT 1");
if (!is_file($source . '/config.php') || filesize($source . '/config.php') === 0) {
    throw new RuntimeException('The upstream installer did not complete.');
}
