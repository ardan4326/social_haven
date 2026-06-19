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

        $missing = validateInput($input, ['name', 'sport_type', 'address', 'latitude', 'longitude']);
        if (!empty($missing)) {
            return ['status' => 'error', 'message' => 'Missing fields: ' . implode(', ', $missing), 'httpCode' => 400];
        }

        $image = null;
        if (isset($_FILES['image']) && $_FILES['image']['error'] === UPLOAD_ERR_OK) {
            $image = uploadFile($_FILES['image'], '../../uploads/places/', 'place_');
        }

        $user_id = (int)$user['id'];
        $name = trim($input['name']);
        $sport_type = ucfirst(strtolower(trim($input['sport_type'])));
        $allowedSports = ['Futsal', 'Jogging', 'Badminton'];
        if (!in_array($sport_type, $allowedSports)) {
            return ['status' => 'error', 'message' => 'Invalid sport type. Must be Futsal, Jogging, or Badminton', 'httpCode' => 400];
        }
        $address = trim($input['address']);
        $latitude = (float)$input['latitude'];
        $longitude = (float)$input['longitude'];
        $booking_price = isset($input['booking_price']) ? (float)$input['booking_price'] : null;
        $description = isset($input['description']) ? trim($input['description']) : null;

        try {
            $stmt = $db->prepare(
                "INSERT INTO sports_places (user_id, name, sport_type, address, latitude, longitude, image, booking_price, description, created_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())"
            );
            $stmt->execute([$user_id, $name, $sport_type, $address, $latitude, $longitude, $image, $booking_price, $description]);
            $place_id = $db->lastInsertId();

            return ['status' => 'success', 'message' => 'Place created', 'data' => ['id' => $place_id], 'httpCode' => 201];
        } catch (Exception $e) {
            return ['status' => 'error', 'message' => 'Failed to create place', 'httpCode' => 500];
        }
    }
}
