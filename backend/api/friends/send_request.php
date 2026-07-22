<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class send_requestHandler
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

        $missing = validateInput($input, ['receiver_id']);
        if (!empty($missing)) {
            return ['status' => 'error', 'message' => 'Missing fields: ' . implode(', ', $missing), 'httpCode' => 400];
        }

        $receiver_id = (int)$input['receiver_id'];
        $sender_id = (int)$user['id'];

        if ($sender_id === $receiver_id) {
            return ['status' => 'error', 'message' => 'Cannot send friend request to yourself', 'httpCode' => 400];
        }

        $stmt = $db->prepare("SELECT id FROM users WHERE id = ?");
        $stmt->execute([$receiver_id]);
        if (!$stmt->fetch()) {
            return ['status' => 'error', 'message' => 'User not found', 'httpCode' => 404];
        }

        $stmt = $db->prepare("SELECT id FROM friends WHERE user_id = ? AND friend_id = ?");
        $stmt->execute([$sender_id, $receiver_id]);
        if ($stmt->fetch()) {
            return ['status' => 'error', 'message' => 'Already friends', 'httpCode' => 409];
        }

        $stmt = $db->prepare(
            "SELECT id FROM friend_requests
             WHERE ((sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?))
             AND status = 'pending'"
        );
        $stmt->execute([$sender_id, $receiver_id, $receiver_id, $sender_id]);
        if ($stmt->fetch()) {
            return ['status' => 'error', 'message' => 'Friend request already pending', 'httpCode' => 409];
        }

        try {
            $db->beginTransaction();

            $stmt = $db->prepare("INSERT INTO friend_requests (sender_id, receiver_id, status, created_at) VALUES (?, ?, 'pending', NOW())");
            $stmt->execute([$sender_id, $receiver_id]);
            $request_id = $db->lastInsertId();

            $stmt = $db->prepare("INSERT INTO notifications (user_id, sender_id, type, title, body, is_read, created_at) VALUES (?, ?, 'friend_request', ?, ?, 0, NOW())");
            $title = 'Permintaan pertemanan';
            $body = 'You have a new friend request from ' . $user['name'];
            $stmt->execute([$receiver_id, $sender_id, $title, $body]);

            $db->commit();

            return ['status' => 'success', 'message' => 'Friend request sent', 'data' => ['request_id' => $request_id], 'httpCode' => 201];
        } catch (Exception $e) {
            $db->rollBack();
            return ['status' => 'error', 'message' => 'Failed to send friend request', 'httpCode' => 500];
        }
    }
}
