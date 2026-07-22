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
            "SELECT u.id, u.name, u.username, u.photo, u.city, u.favorite_sport, u.status, u.last_seen
             FROM friends f
             JOIN users u ON f.friend_id = u.id
             WHERE f.user_id = ?
             ORDER BY u.name ASC"
        );
        $stmt->execute([$user_id]);
        $friends = $stmt->fetchAll();

        return ['status' => 'success', 'data' => $friends, 'httpCode' => 200];
    }
}
