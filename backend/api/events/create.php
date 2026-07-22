<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class createHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'POST') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $db = (new Database())->getConnection();

        $token = getAuthUser();
        if (!$token) {
            sendResponse('error', 'Authentication required', null, 401);
        }

        $user = verifyToken($db, $token);
        if (!$user) {
            sendResponse('error', 'Invalid or expired token', null, 401);
        }

        $data = array_merge($input, $_POST);

        $errors = validateInput($data, ['title', 'sport_type', 'location', 'date', 'time']);
        if (!empty($errors)) {
            sendResponse('error', 'Validation failed', $errors, 400);
        }

        $sportType = ucfirst(strtolower($data['sport_type']));
        $allowedSports = ['Futsal', 'Jogging', 'Badminton'];
        if (!in_array($sportType, $allowedSports)) {
            sendResponse('error', 'Invalid sport type. Must be Futsal, Jogging, or Badminton', null, 400);
        }

        $title = $data['title'];
        $location = $data['location'];
        $date = $data['date'];
        $time = $data['time'];
        $latitude = $data['latitude'] ?? null;
        $longitude = $data['longitude'] ?? null;
        $description = $data['description'] ?? null;
        $maxParticipants = isset($data['max_participants']) ? (int)$data['max_participants'] : 10;
        $bookingPrice = isset($data['booking_price']) ? (float)$data['booking_price'] : 0;

        $image = 'default_event.jpg';
        if (isset($_FILES['image'])) {
            $uploaded = uploadFile($_FILES['image'], __DIR__ . '/../../uploads/', 'event');
            if ($uploaded) {
                $image = $uploaded;
            }
        }

        $stmt = $db->prepare("INSERT INTO events (creator_id, title, sport_type, image, location, latitude, longitude, event_date, event_time, description, max_participants, booking_price) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([$user['id'], $title, $sportType, $image, $location, $latitude, $longitude, $date, $time, $description, $maxParticipants, $bookingPrice]);

        $eventId = $db->lastInsertId();

        $stmt = $db->prepare("SELECT * FROM events WHERE id = ?");
        $stmt->execute([$eventId]);
        $event = $stmt->fetch();

        return ['status' => 'success', 'message' => 'Event created', 'data' => $event];
    }
}
