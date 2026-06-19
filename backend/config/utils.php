<?php
function sendResponse($status, $message, $data = null, $httpCode = 200) {
    http_response_code($httpCode);
    $response = ['status' => $status, 'message' => $message];
    if ($data !== null) $response['data'] = $data;
    echo json_encode($response);
    exit;
}

function validateInput($data, $fields) {
    $errors = [];
    foreach ($fields as $field) {
        if (!isset($data[$field]) || empty(trim($data[$field]))) {
            $errors[] = "$field is required";
        }
    }
    return $errors;
}

function generateToken($length = 64) {
    return bin2hex(random_bytes($length / 2));
}

function getAuthUser() {
    if (function_exists('getallheaders')) {
        $headers = getallheaders();
        if (is_array($headers)) {
            if (isset($headers['Authorization'])) {
                return str_replace('Bearer ', '', $headers['Authorization']);
            }
            foreach ($headers as $key => $value) {
                if (strtolower($key) === 'authorization') {
                    return str_replace('Bearer ', '', $value);
                }
            }
        }
    }
    if (isset($_SERVER['HTTP_AUTHORIZATION'])) {
        return str_replace('Bearer ', '', $_SERVER['HTTP_AUTHORIZATION']);
    }
    if (isset($_SERVER['REDIRECT_HTTP_AUTHORIZATION'])) {
        return str_replace('Bearer ', '', $_SERVER['REDIRECT_HTTP_AUTHORIZATION']);
    }
    return null;
}

function verifyToken($db, $token) {
    $stmt = $db->prepare("SELECT u.* FROM users u 
        INNER JOIN remember_tokens rt ON u.id = rt.user_id 
        WHERE rt.token = ? AND rt.expires_at > NOW()");
    $stmt->execute([$token]);
    return $stmt->fetch();
}

function uploadFile($file, $targetDir = '../uploads/', $prefix = 'file') {
    if (!isset($file)) return null;
    if ($file['error'] !== UPLOAD_ERR_OK) {
        error_log('Upload error code: ' . $file['error'] . ' for file: ' . ($file['name'] ?? 'unknown'));
        return null;
    }

    // Resolve to an absolute path using realpath if possible
    $targetDir = str_replace('/', DIRECTORY_SEPARATOR, $targetDir);
    $targetDir = rtrim($targetDir, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR;

    // Create directory if it doesn't exist
    if (!is_dir($targetDir)) {
        if (!mkdir($targetDir, 0777, true)) {
            error_log('Failed to create upload directory: ' . $targetDir);
            return null;
        }
    }

    // Resolve '..' segments now that dir exists
    $resolved = realpath($targetDir);
    if ($resolved === false) {
        error_log('realpath failed for: ' . $targetDir);
        return null;
    }
    $targetDir = $resolved . DIRECTORY_SEPARATOR;

    if (!is_writable($targetDir)) {
        error_log('Upload directory not writable: ' . $targetDir);
        return null;
    }

    $ext = pathinfo($file['name'], PATHINFO_EXTENSION);
    $filename = $prefix . '_' . time() . '_' . uniqid() . '.' . $ext;
    $targetPath = $targetDir . $filename;

    if (move_uploaded_file($file['tmp_name'], $targetPath)) {
        return $filename;
    }

    error_log('move_uploaded_file failed. From: ' . ($file['tmp_name'] ?? '?') . ' To: ' . $targetPath);
    return null;
}
