<?php
header('Content-Type: application/json');

// CORS: echo origin when present and mark Vary to help caches
$origin = isset($_SERVER['HTTP_ORIGIN']) ? $_SERVER['HTTP_ORIGIN'] : '*';
header('Vary: Origin');
header('Access-Control-Allow-Origin: ' . $origin);
// Note: for local development we allow credentials; if you set '*' consider disabling credentials
header('Access-Control-Allow-Credentials: true');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS, PATCH');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With, Accept, Origin');
header('Access-Control-Expose-Headers: Authorization');
header('Access-Control-Max-Age: 86400');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/config/utils.php';

$requestUri = $_SERVER['REQUEST_URI'];
$basePath = '/backend';
$path = str_replace($basePath, '', parse_url($requestUri, PHP_URL_PATH));
$path = '/' . trim($path, '/');
$method = $_SERVER['REQUEST_METHOD'];
$rawBody = file_get_contents('php://input');
$jsonInput = json_decode($rawBody, true);
$input = array_merge($_GET, $_POST, is_array($jsonInput) ? $jsonInput : []);

try {
    // Auth routes
    if (preg_match('#^/api/auth/(\w+)$#', $path, $m)) {
        require_once __DIR__ . "/api/auth/{$m[1]}.php";
        $class = $m[1] . 'Handler';
        $handler = new $class();
        $result = $handler->handle($method, $input);
        if (is_array($result) && isset($result['httpCode'])) {
            http_response_code((int)$result['httpCode']);
        }
        echo json_encode($result);
        exit;
    }

    // User routes
    if (preg_match('#^/api/users/(\w+)$#', $path, $m)) {
        require_once __DIR__ . "/api/users/{$m[1]}.php";
        $class = $m[1] . 'Handler';
        $handler = new $class();
        $result = $handler->handle($method, $input);
        if (is_array($result) && isset($result['httpCode'])) {
            http_response_code((int)$result['httpCode']);
        }
        echo json_encode($result);
        exit;
    }

    // Event routes
    if (preg_match('#^/api/events/(\w+)$#', $path, $m)) {
        require_once __DIR__ . "/api/events/{$m[1]}.php";
        $class = $m[1] . 'Handler';
        $handler = new $class();
        $result = $handler->handle($method, $input);
        if (is_array($result) && isset($result['httpCode'])) {
            http_response_code((int)$result['httpCode']);
        }
        echo json_encode($result);
        exit;
    }

    // Friend routes
    if (preg_match('#^/api/friends/(\w+)$#', $path, $m)) {
        require_once __DIR__ . "/api/friends/{$m[1]}.php";
        $class = $m[1] . 'Handler';
        $handler = new $class();
        $result = $handler->handle($method, $input);
        if (is_array($result) && isset($result['httpCode'])) {
            http_response_code((int)$result['httpCode']);
        }
        echo json_encode($result);
        exit;
    }

    // Chat routes
    if (preg_match('#^/api/chat/(\w+)$#', $path, $m)) {
        require_once __DIR__ . "/api/chat/{$m[1]}.php";
        $class = $m[1] . 'Handler';
        $handler = new $class();
        $result = $handler->handle($method, $input);
        if (is_array($result) && isset($result['httpCode'])) {
            http_response_code((int)$result['httpCode']);
        }
        echo json_encode($result);
        exit;
    }

    // Place routes
    if (preg_match('#^/api/places/(\w+)$#', $path, $m)) {
        require_once __DIR__ . "/api/places/{$m[1]}.php";
        $class = $m[1] . 'Handler';
        $handler = new $class();
        $result = $handler->handle($method, $input);
        if (is_array($result) && isset($result['httpCode'])) {
            http_response_code((int)$result['httpCode']);
        }
        echo json_encode($result);
        exit;
    }

    // Partner routes
    if (preg_match('#^/api/partners/(\w+)$#', $path, $m)) {
        require_once __DIR__ . "/api/partners/{$m[1]}.php";
        $class = $m[1] . 'Handler';
        $handler = new $class();
        $result = $handler->handle($method, $input);
        if (is_array($result) && isset($result['httpCode'])) {
            http_response_code((int)$result['httpCode']);
        }
        echo json_encode($result);
        exit;
    }

    sendResponse('error', 'Route not found', null, 404);

} catch (Exception $e) {
    sendResponse('error', $e->getMessage(), null, 500);
}
