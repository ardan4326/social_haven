<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class createHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'POST') {
            return ['status' => 'error', 'message' => 'Method not allowed', 'httpCode' => 405];
        }

        $db = (new Database())->getConnection();
        $user = verifyToken($db, getAuthUser());
        if (!$user) {
            return ['status' => 'error', 'message' => 'Unauthorized', 'httpCode' => 401];
        }

        $missing = validateInput($input, ['sport_type', 'location', 'date', 'time']);
        if (!empty($missing)) {
            return ['status' => 'error', 'message' => 'Missing fields: ' . implode(', ', $missing), 'httpCode' => 400];
        }

        $user_id = (int)$user['id'];
        $sport_type = trim($input['sport_type']);
        $location = trim($input['location']);
        $date = trim($input['date']);
        $time = trim($input['time']);
        $latitude = isset($input['latitude']) ? (float)$input['latitude'] : null;
        $longitude = isset($input['longitude']) ? (float)$input['longitude'] : null;
        $description = isset($input['description']) ? trim($input['description']) : null;

        try {
            $stmt = $db->prepare(
                "INSERT INTO partner_posts (user_id, sport_type, location, date, time, latitude, longitude, description, created_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())"
            );
            $stmt->execute([$user_id, $sport_type, $location, $date, $time, $latitude, $longitude, $description]);
            $post_id = $db->lastInsertId();

            return ['status' => 'success', 'message' => 'Partner post created', 'data' => ['id' => $post_id], 'httpCode' => 201];
        } catch (Exception $e) {
            return ['status' => 'error', 'message' => 'Failed to create partner post', 'httpCode' => 500];
        }
    }
}
