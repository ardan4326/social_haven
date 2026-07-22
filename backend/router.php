<?php
// Simple router for PHP built-in server to forward non-file requests to index.php
$uri = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));
$requested = __DIR__ . $uri;

if (php_sapi_name() === 'cli-server') {
    // If the request is for an existing file, let the built-in server serve it
    if ($uri !== '/' && file_exists($requested) && is_file($requested)) {
        return false;
    }
}

require_once __DIR__ . '/index.php';
