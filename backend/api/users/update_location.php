<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../helpers.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse('error', 'Method not allowed', null, 405);
}

try {
    $currentUserId = getCurrentUserId();
    if (!$currentUserId) {
        sendResponse('error', 'Unauthenticated', null, 401);
    }

    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }

    $latitude = isset($input['latitude']) ? floatval($input['latitude']) : null;
    $longitude = isset($input['longitude']) ? floatval($input['longitude']) : null;

    if ($latitude === null || $longitude === null) {
        sendResponse('error', 'latitude and longitude are required', null, 400);
    }

    if ($latitude < -90 || $latitude > 90 || $longitude < -180 || $longitude > 180) {
        sendResponse('error', 'Invalid coordinates', null, 400);
    }

    $db = getDbConnection();

    $stmt = $db->prepare(
        "UPDATE users SET latitude = ?, longitude = ?, location_updated_at = NOW() WHERE id = ?"
    );
    $stmt->execute([$latitude, $longitude, $currentUserId]);

    sendResponse('success', 'Location updated');
} catch (PDOException $e) {
    sendResponse('error', 'Database error: ' . $e->getMessage(), null, 500);
} catch (Exception $e) {
    sendResponse('error', $e->getMessage(), null, 500);
}
