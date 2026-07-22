<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class searchHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'GET') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $db = (new Database())->getConnection();

        $query = $_GET['q'] ?? '';
        if (empty(trim($query))) {
            sendResponse('error', 'Search query is required', null, 400);
        }

        $token = getAuthUser();
        $currentUserId = null;
        if ($token) {
            $user = verifyToken($db, $token);
            if ($user) {
                $currentUserId = $user['id'];
            }
        }

        $searchTerm = '%' . $query . '%';

        $sql = "SELECT id, uid, name, username, photo, city, favorite_sport FROM users WHERE (name LIKE ? OR username LIKE ?)";
        $params = [$searchTerm, $searchTerm];

        if ($currentUserId) {
            $sql .= " AND id != ?";
            $params[] = $currentUserId;
        }

        $sql .= " LIMIT 20";

        $stmt = $db->prepare($sql);
        $stmt->execute($params);
        $users = $stmt->fetchAll();

        if ($currentUserId) {
            foreach ($users as &$u) {
                $stmt = $db->prepare("SELECT COUNT(*) as count FROM friends WHERE (user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)");
                $stmt->execute([$currentUserId, $u['id'], $u['id'], $currentUserId]);
                $u['is_friend'] = $stmt->fetch()['count'] > 0;

                $stmt = $db->prepare("SELECT status FROM friend_requests WHERE (sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?) ORDER BY updated_at DESC LIMIT 1");
                $stmt->execute([$currentUserId, $u['id'], $u['id'], $currentUserId]);
                $request = $stmt->fetch();
                $u['friend_request_status'] = $request ? $request['status'] : null;
            }
        } else {
            foreach ($users as &$u) {
                $u['is_friend'] = false;
                $u['friend_request_status'] = null;
            }
        }

        return ['status' => 'success', 'message' => 'Search results', 'data' => $users];
    }
}
