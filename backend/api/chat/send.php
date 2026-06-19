<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class sendHandler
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
            return ['status' => 'error', 'message' => 'Cannot send message to yourself', 'httpCode' => 400];
        }

        $text = isset($input['text']) ? trim($input['text']) : '';
        $image = null;

        if (isset($_FILES['image']) && $_FILES['image']['error'] === UPLOAD_ERR_OK) {
            $image = uploadFile($_FILES['image'], '../../uploads/chat/', 'chat_');
        }

        if (empty($text) && !$image) {
            return ['status' => 'error', 'message' => 'Text or image is required', 'httpCode' => 400];
        }

        $stmt = $db->prepare("SELECT id, name FROM users WHERE id = ?");
        $stmt->execute([$receiver_id]);
        $receiver = $stmt->fetch();
        if (!$receiver) {
            return ['status' => 'error', 'message' => 'Receiver not found', 'httpCode' => 404];
        }

        try {
            $db->beginTransaction();

            $stmt = $db->prepare("SELECT id FROM chats WHERE (sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?)");
            $stmt->execute([$sender_id, $receiver_id, $receiver_id, $sender_id]);
            $chat = $stmt->fetch();

            if ($chat) {
                $chat_id = $chat['id'];
            } else {
                $stmt = $db->prepare("INSERT INTO chats (sender_id, receiver_id, created_at) VALUES (?, ?, NOW())");
                $stmt->execute([$sender_id, $receiver_id]);
                $chat_id = $db->lastInsertId();
            }

            $stmt = $db->prepare(
                "INSERT INTO messages (chat_id, sender_id, receiver_id, text, image, is_read, timestamp)
                 VALUES (?, ?, ?, ?, ?, 0, NOW())"
            );
            $stmt->execute([$chat_id, $sender_id, $receiver_id, $text, $image]);
            $message_id = $db->lastInsertId();

            $last_message_content = !empty($text) ? $text : 'Image';
            $stmt = $db->prepare("UPDATE chats SET last_message = ?, last_time = NOW() WHERE id = ?");
            $stmt->execute([$last_message_content, $chat_id]);

            $stmt = $db->prepare("INSERT INTO notifications (user_id, sender_id, type, title, body, is_read, created_at) VALUES (?, ?, 'message', ?, ?, 0, NOW())");
            $title = 'Pesan baru';
            $body = 'New message from ' . $user['name'];
            $stmt->execute([$receiver_id, $sender_id, $title, $body]);

            $db->commit();

            $message_data = [
                'id'              => $message_id,
                'chat_id'         => $chat_id,
                'sender_id'       => $sender_id,
                'receiver_id'     => $receiver_id,
                'text'            => $text,
                'image'           => $image,
                'is_read'         => 0,
                'timestamp'       => date('Y-m-d H:i:s'),
            ];

            return ['status' => 'success', 'message' => 'Message sent', 'data' => $message_data, 'httpCode' => 201];
        } catch (Exception $e) {
            $db->rollBack();
            return ['status' => 'error', 'message' => 'Failed to send message', 'httpCode' => 500];
        }
    }
}
