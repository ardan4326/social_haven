<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class messagesHandler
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

        $chat_id = isset($input['chat_id']) ? (int)$input['chat_id'] : 0;
        if (!$chat_id) {
            return ['status' => 'error', 'message' => 'chat_id is required', 'httpCode' => 400];
        }

        $user_id = (int)$user['id'];
        $page = isset($input['page']) ? max(1, (int)$input['page']) : 1;
        $limit = isset($input['limit']) ? min(100, max(1, (int)$input['limit'])) : 50;
        $offset = ($page - 1) * $limit;

        $stmt = $db->prepare("SELECT id FROM chats WHERE id = ? AND (sender_id = ? OR receiver_id = ?)");
        $stmt->execute([$chat_id, $user_id, $user_id]);
        if (!$stmt->fetch()) {
            return ['status' => 'error', 'message' => 'Chat not found', 'httpCode' => 404];
        }

        $stmt = $db->prepare("UPDATE messages SET is_read = 1 WHERE chat_id = ? AND receiver_id = ? AND is_read = 0");
        $stmt->execute([$chat_id, $user_id]);

        $stmt = $db->prepare(
            "SELECT m.id, m.chat_id, m.sender_id, m.receiver_id, m.text, m.image, m.is_read, m.timestamp,
                    u.name AS sender_name, u.photo AS sender_photo
             FROM messages m
             JOIN users u ON m.sender_id = u.id
             WHERE m.chat_id = ?
             ORDER BY m.timestamp ASC
             LIMIT $limit OFFSET $offset"
        );
        $stmt->execute([$chat_id]);
        $messages = $stmt->fetchAll();

        $stmt = $db->prepare("SELECT COUNT(*) AS total FROM messages WHERE chat_id = ?");
        $stmt->execute([$chat_id]);
        $total = (int)$stmt->fetch()['total'];

        return [
            'status' => 'success',
            'data'   => [
                'messages'    => $messages,
                'total'       => $total,
                'page'        => $page,
                'limit'       => $limit,
                'total_pages' => ceil($total / $limit),
            ],
            'httpCode' => 200,
        ];
    }
}
