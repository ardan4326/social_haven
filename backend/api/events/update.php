<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class updateHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'POST') {
            return ['status' => 'error', 'message' => 'Method not allowed', 'httpCode' => 405];
        }

        $db = (new Database())->getConnection();

        $token = getAuthUser();
        if (!$token) {
            return ['status' => 'error', 'message' => 'Authentication required', 'httpCode' => 401];
        }

        $user = verifyToken($db, $token);
        if (!$user) {
            return ['status' => 'error', 'message' => 'Invalid or expired token', 'httpCode' => 401];
        }

        $data = array_merge($input, $_POST);

        $missing = validateInput($data, ['event_id']);
        if (!empty($missing)) {
            return ['status' => 'error', 'message' => 'Missing fields: ' . implode(', ', $missing), 'httpCode' => 400];
        }

        $eventId = (int)$data['event_id'];

        $stmt = $db->prepare("SELECT * FROM events WHERE id = ?");
        $stmt->execute([$eventId]);
        $event = $stmt->fetch();

        if (!$event) {
            return ['status' => 'error', 'message' => 'Event not found', 'httpCode' => 404];
        }

        if ((int)$event['creator_id'] !== (int)$user['id']) {
            return ['status' => 'error', 'message' => 'Only the event creator can update the event', 'httpCode' => 403];
        }

        $fields = [];
        $params = [];

        if (isset($data['title'])) { $fields[] = 'title = ?'; $params[] = $data['title']; }
        if (isset($data['sport_type'])) { $fields[] = 'sport_type = ?'; $params[] = ucfirst(strtolower($data['sport_type'])); }
        if (isset($data['location'])) { $fields[] = 'location = ?'; $params[] = $data['location']; }
        if (isset($data['latitude'])) { $fields[] = 'latitude = ?'; $params[] = $data['latitude']; }
        if (isset($data['longitude'])) { $fields[] = 'longitude = ?'; $params[] = $data['longitude']; }
        if (isset($data['date'])) { $fields[] = 'event_date = ?'; $params[] = $data['date']; }
        if (isset($data['time'])) { $fields[] = 'event_time = ?'; $params[] = $data['time']; }
        if (isset($data['description'])) { $fields[] = 'description = ?'; $params[] = $data['description']; }
        if (isset($data['max_participants'])) { $fields[] = 'max_participants = ?'; $params[] = (int)$data['max_participants']; }
        if (isset($data['booking_price'])) { $fields[] = 'booking_price = ?'; $params[] = $data['booking_price']; }

        // handle image upload if provided
        if (isset($_FILES['image'])) {
            $uploaded = uploadFile($_FILES['image'], __DIR__ . '/../../uploads/', 'event');
            if ($uploaded) {
                $fields[] = 'image = ?';
                $params[] = $uploaded;
            }
        }

        if (!empty($fields)) {
            $params[] = $eventId;
            $sql = "UPDATE events SET " . implode(', ', $fields) . " WHERE id = ?";
            $stmt = $db->prepare($sql);
            $stmt->execute($params);
        }

        $stmt = $db->prepare("SELECT * FROM events WHERE id = ?");
        $stmt->execute([$eventId]);
        $updated = $stmt->fetch();

        return ['status' => 'success', 'message' => 'Event updated', 'data' => $updated, 'httpCode' => 200];
    }
}
