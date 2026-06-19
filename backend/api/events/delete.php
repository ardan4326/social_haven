<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class deleteHandler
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
            return ['status' => 'error', 'message' => 'Only the event creator can delete the event', 'httpCode' => 403];
        }

        $stmt = $db->prepare("DELETE FROM events WHERE id = ?");
        $stmt->execute([$eventId]);

        return ['status' => 'success', 'message' => 'Event deleted', 'httpCode' => 200];
    }
}
