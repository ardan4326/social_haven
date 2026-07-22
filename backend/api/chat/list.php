<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class listHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'GET') {
            return ['status' => 'error', 'message' => 'Method not allowed', 'httpCode' => 405];
        }

        $db = (new Database())->getConnection();
        $user = verifyToken($db, getAuthUser());
        if (!$user) {
            return ['status' => 'error', 'message' => 'Unauthorized', 'httpCode' => 401];
        }

        $user_id = (int)$user['id'];

        $stmt = $db->prepare(
            "SELECT c.id, c.sender_id, c.receiver_id, c.last_message, c.last_time, c.created_at,
                    u.id AS other_user_id, u.name, u.username, u.photo, u.favorite_sport, u.status,
                    (SELECT COUNT(*) FROM messages WHERE chat_id = c.id AND receiver_id = ? AND is_read = 0) AS unread_count
             FROM chats c
             JOIN users u ON (CASE WHEN c.sender_id = ? THEN c.receiver_id ELSE c.sender_id END) = u.id
             WHERE c.sender_id = ? OR c.receiver_id = ?
             ORDER BY c.last_time DESC"
        );
        $stmt->execute([$user_id, $user_id, $user_id, $user_id]);
        $rows = $stmt->fetchAll();

        $chats = array_map(function ($row) {
            return [
                'id'           => (int)$row['id'],
                'sender_id'    => (int)$row['sender_id'],
                'receiver_id'  => (int)$row['receiver_id'],
                'last_message' => $row['last_message'],
                'last_time'    => $row['last_time'],
                'unread_count' => (int)$row['unread_count'],
                'other_user'   => [
                    'id'             => (int)$row['other_user_id'],
                    'uid'            => '',
                    'name'           => $row['name'],
                    'username'       => $row['username'],
                    'email'          => '',
                    'photo'          => $row['photo'],
                    'favorite_sport' => $row['favorite_sport'],
                    'status'         => $row['status'],
                ],
            ];
        }, $rows);

        return ['status' => 'success', 'data' => $chats, 'httpCode' => 200];
    }
}
