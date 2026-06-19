<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class detailHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'GET') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $db = (new Database())->getConnection();

        $eventId = $_GET['event_id'] ?? null;
        if (!$eventId) {
            sendResponse('error', 'Event ID is required', null, 400);
        }

        $stmt = $db->prepare("SELECT e.*, u.name as creator_name, u.photo as creator_photo, u.whatsapp as creator_whatsapp,
                (SELECT COUNT(*) FROM event_participants WHERE event_id = e.id) as participant_count
                FROM events e
                INNER JOIN users u ON e.creator_id = u.id
                WHERE e.id = ?");
        $stmt->execute([$eventId]);
        $event = $stmt->fetch();

        if (!$event) {
            sendResponse('error', 'Event not found', null, 404);
        }

        $stmt = $db->prepare("SELECT ep.*, u.name as user_name, u.photo as user_photo
                FROM event_participants ep
                INNER JOIN users u ON ep.user_id = u.id
                WHERE ep.event_id = ?
                ORDER BY ep.registered_at ASC");
        $stmt->execute([$eventId]);
        $event['participants'] = $stmt->fetchAll();

        $token = getAuthUser();
        $event['is_registered'] = false;
        $event['is_creator'] = false;

        if ($token) {
            $user = verifyToken($db, $token);
            if ($user) {
                $stmt = $db->prepare("SELECT COUNT(*) as count FROM event_participants WHERE event_id = ? AND user_id = ?");
                $stmt->execute([$eventId, $user['id']]);
                $event['is_registered'] = $stmt->fetch()['count'] > 0;
                $event['is_creator'] = (int)$event['creator_id'] === (int)$user['id'];
            }
        }

        $event['participant_count'] = (int)$event['participant_count'];
        if (isset($event['max_participants'])) {
            $event['max_participants'] = (int)$event['max_participants'];
        }

        return ['status' => 'success', 'message' => 'Event detail', 'data' => $event];
    }
}
