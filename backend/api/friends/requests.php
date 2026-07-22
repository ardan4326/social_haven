<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class requestsHandler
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
            "SELECT fr.id, fr.sender_id, fr.receiver_id, fr.status, fr.created_at, u.id AS user_id, u.name, u.username, u.photo, u.city, u.favorite_sport
             FROM friend_requests fr
             JOIN users u ON fr.sender_id = u.id
             WHERE fr.receiver_id = ? AND fr.status = 'pending'
             ORDER BY fr.created_at DESC"
        );
        $stmt->execute([$user_id]);
        $incomingRows = $stmt->fetchAll();

        $stmt = $db->prepare(
            "SELECT fr.id, fr.sender_id, fr.receiver_id, fr.status, fr.created_at, u.id AS user_id, u.name, u.username, u.photo, u.city, u.favorite_sport
             FROM friend_requests fr
             JOIN users u ON fr.receiver_id = u.id
             WHERE fr.sender_id = ? AND fr.status = 'pending'
             ORDER BY fr.created_at DESC"
        );
        $stmt->execute([$user_id]);
        $outgoingRows = $stmt->fetchAll();

        $incoming = array_map(function ($row) {
            return [
                'id' => $row['id'],
                'sender_id' => $row['sender_id'],
                'receiver_id' => $row['receiver_id'],
                'status' => $row['status'],
                'created_at' => $row['created_at'],
                'sender' => [
                    'id' => $row['user_id'],
                    'uid' => '',
                    'name' => $row['name'],
                    'username' => $row['username'],
                    'email' => '',
                    'whatsapp' => null,
                    'gender' => null,
                    'city' => $row['city'],
                    'photo' => $row['photo'],
                    'favorite_sport' => $row['favorite_sport'],
                    'status' => null,
                    'friend_request_status' => null,
                    'last_seen' => null,
                    'created_at' => null,
                ],
            ];
        }, $incomingRows);

        $outgoing = array_map(function ($row) {
            return [
                'id' => $row['id'],
                'sender_id' => $row['sender_id'],
                'receiver_id' => $row['receiver_id'],
                'status' => $row['status'],
                'created_at' => $row['created_at'],
                'receiver' => [
                    'id' => $row['user_id'],
                    'uid' => '',
                    'name' => $row['name'],
                    'username' => $row['username'],
                    'email' => '',
                    'whatsapp' => null,
                    'gender' => null,
                    'city' => $row['city'],
                    'photo' => $row['photo'],
                    'favorite_sport' => $row['favorite_sport'],
                    'status' => null,
                    'friend_request_status' => null,
                    'last_seen' => null,
                    'created_at' => null,
                ],
            ];
        }, $outgoingRows);

        return ['status' => 'success', 'data' => ['incoming' => $incoming, 'outgoing' => $outgoing], 'httpCode' => 200];
    }
}
