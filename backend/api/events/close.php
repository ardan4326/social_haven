<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class closeHandler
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

        $missing = validateInput($input, ['event_id']);
        if (!empty($missing)) {
            return ['status' => 'error', 'message' => 'Missing fields: ' . implode(', ', $missing), 'httpCode' => 400];
        }

        $eventId = (int)$input['event_id'];
        $userId = (int)$user['id'];

        $stmt = $db->prepare("SELECT creator_id, status FROM events WHERE id = ?");
        $stmt->execute([$eventId]);
        $event = $stmt->fetch();

        if (!$event) {
            return ['status' => 'error', 'message' => 'Event not found', 'httpCode' => 404];
        }

        if ((int)$event['creator_id'] !== $userId) {
            return ['status' => 'error', 'message' => 'Only the event creator can close the event', 'httpCode' => 403];
        }

        if ($event['status'] === 'closed') {
            return ['status' => 'success', 'message' => 'Event has already been closed', 'httpCode' => 200];
        }

        $stmt = $db->prepare("UPDATE events SET status = 'closed' WHERE id = ?");
        $stmt->execute([$eventId]);

        return ['status' => 'success', 'message' => 'Event registration closed', 'httpCode' => 200];
    }
}
