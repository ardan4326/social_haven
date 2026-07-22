<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class registerHandler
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

        $errors = validateInput($data, ['event_id', 'name', 'whatsapp']);
        if (!empty($errors)) {
            sendResponse('error', 'Validation failed', $errors, 400);
        }

        $eventId = $data['event_id'];
        $name = $data['name'];
        $whatsapp = $data['whatsapp'];

        $stmt = $db->prepare("SELECT * FROM events WHERE id = ?");
        $stmt->execute([$eventId]);
        $event = $stmt->fetch();

        if (!$event) {
            sendResponse('error', 'Event not found', null, 404);
        }

        if ((int)$event['creator_id'] === (int)$user['id']) {
            sendResponse('error', 'You cannot register for your own event', null, 400);
        }

        if ($event['status'] !== 'open') {
            sendResponse('error', 'Event is not open for registration', null, 400);
        }

        $stmt = $db->prepare("SELECT COUNT(*) as count FROM event_participants WHERE event_id = ?");
        $stmt->execute([$eventId]);
        $currentCount = (int)$stmt->fetch()['count'];

        if ($currentCount >= (int)$event['max_participants']) {
            sendResponse('error', 'Event is full', null, 400);
        }

        $stmt = $db->prepare("SELECT COUNT(*) as count FROM event_participants WHERE event_id = ? AND user_id = ?");
        $stmt->execute([$eventId, $user['id']]);
        if ($stmt->fetch()['count'] > 0) {
            sendResponse('error', 'You are already registered for this event', null, 400);
        }

        $stmt = $db->prepare("INSERT INTO event_participants (event_id, user_id, name, whatsapp) VALUES (?, ?, ?, ?)");
        $stmt->execute([$eventId, $user['id'], $name, $whatsapp]);

        $stmt = $db->prepare("INSERT INTO notifications (user_id, sender_id, type, title, body) VALUES (?, ?, 'event_registration', ?, ?)");
        $title = 'New Event Registration';
        $body = $name . ' has registered for your event: ' . $event['title'];
        $stmt->execute([$event['creator_id'], $user['id'], $title, $body]);

        return ['status' => 'success', 'message' => 'Successfully registered for event'];
    }
}
