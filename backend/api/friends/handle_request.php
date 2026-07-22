<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class handle_requestHandler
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

        $missing = validateInput($input, ['request_id', 'action']);
        if (!empty($missing)) {
            return ['status' => 'error', 'message' => 'Missing fields: ' . implode(', ', $missing), 'httpCode' => 400];
        }

        if (!in_array($input['action'], ['accepted', 'rejected'])) {
            return ['status' => 'error', 'message' => "Action must be 'accepted' or 'rejected'", 'httpCode' => 400];
        }

        $request_id = (int)$input['request_id'];
        $user_id = (int)$user['id'];

        $stmt = $db->prepare(
            "SELECT fr.*, u.name AS sender_name, u.id AS sender_id
             FROM friend_requests fr
             JOIN users u ON fr.sender_id = u.id
             WHERE fr.id = ? AND fr.receiver_id = ? AND fr.status = 'pending'"
        );
        $stmt->execute([$request_id, $user_id]);
        $request = $stmt->fetch();

        if (!$request) {
            return ['status' => 'error', 'message' => 'Friend request not found', 'httpCode' => 404];
        }

        $sender_id = (int)$request['sender_id'];

        try {
            $db->beginTransaction();

            $stmt = $db->prepare("UPDATE friend_requests SET status = ?, updated_at = NOW() WHERE id = ?");
            $stmt->execute([$input['action'], $request_id]);

            if ($input['action'] === 'accepted') {
                $stmt = $db->prepare("INSERT INTO friends (user_id, friend_id, created_at) VALUES (?, ?, NOW())");
                $stmt->execute([$user_id, $sender_id]);
                $stmt->execute([$sender_id, $user_id]);

                $stmt = $db->prepare("INSERT INTO notifications (user_id, sender_id, type, title, body, is_read, created_at) VALUES (?, ?, 'friend_accepted', ?, ?, 0, NOW())");
                $title = 'Permintaan diterima';
                $body = $user['name'] . ' accepted your friend request';
                $stmt->execute([$sender_id, $user_id, $title, $body]);
            }

            $db->commit();

            return ['status' => 'success', 'message' => 'Friend request ' . ($input['action'] === 'accepted' ? 'accepted' : 'rejected'), 'httpCode' => 200];
        } catch (Exception $e) {
            $db->rollBack();
            return ['status' => 'error', 'message' => 'Failed to handle friend request', 'httpCode' => 500];
        }
    }
}
