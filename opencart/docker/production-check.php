<?php

declare(strict_types=1);

require __DIR__ . '/bootstrap.php';

if (!preg_match('/^[a-zA-Z0-9_]{1,24}$/D', DB_PREFIX)) {
    exit(1);
}
$db = new mysqli(DB_HOSTNAME, DB_USERNAME, DB_PASSWORD, DB_DATABASE, (int)DB_PORT);
$rows = $db->query("SELECT value FROM `" . DB_PREFIX . "setting` WHERE `key` = 'config_error_display'");
foreach ($rows as $setting) {
    if ((bool)$setting['value']) {
        fwrite(STDERR, "OpenCart error display must be disabled in production.\n");
        exit(1);
    }
}
