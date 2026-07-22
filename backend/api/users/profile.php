<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class profileHandler
{
    public function handle($method, $input)
    {
        $db = (new Database())->getConnection();

        if ($method === 'GET') {
            return $this->getProfile($db);
        } elseif ($method === 'POST') {
            return $this->updateProfile($db, $input);
        } else {
            sendResponse('error', 'Method not allowed', null, 405);
        }
    }

    private function getProfile($db)
    {
        $userId = $_GET['user_id'] ?? null;
        $token = getAuthUser();
        $currentUserId = null;

        if ($token) {
            $user = verifyToken($db, $token);
            if ($user) {
                $currentUserId = $user['id'];
            }
        }

        if ($userId) {
            $stmt = $db->prepare("SELECT id, uid, name, username, email, whatsapp, gender, city, photo, favorite_sport, latitude, longitude, status, last_seen, created_at FROM users WHERE id = ?");
            $stmt->execute([$userId]);
            $userData = $stmt->fetch(PDO::FETCH_ASSOC);
        } else {
            if (!$currentUserId) {
                sendResponse('error', 'Authentication required', null, 401);
            }
            $stmt = $db->prepare("SELECT id, uid, name, username, email, whatsapp, gender, city, photo, favorite_sport, latitude, longitude, status, last_seen, created_at FROM users WHERE id = ?");
            $stmt->execute([$currentUserId]);
            $userData = $stmt->fetch(PDO::FETCH_ASSOC);
            $userId = $currentUserId;
        }

        if (!$userData) {
            sendResponse('error', 'User not found', null, 404);
        }

        $stmt = $db->prepare("SELECT COUNT(*) as count FROM friends WHERE user_id = ? OR friend_id = ?");
        $stmt->execute([$userId, $userId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $userData['friend_count'] = (int)($row['count'] ?? 0);

        $stmt = $db->prepare("SELECT COUNT(*) as count FROM events WHERE creator_id = ?");
        $stmt->execute([$userId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $userData['event_count'] = (int)($row['count'] ?? 0);

        $userData['is_friend'] = false;
        $userData['friend_request_status'] = null;

        if ($currentUserId && (int)$currentUserId !== (int)$userId) {
            $stmt = $db->prepare("SELECT COUNT(*) as count FROM friends WHERE (user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)");
            $stmt->execute([$currentUserId, $userId, $userId, $currentUserId]);
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            $userData['is_friend'] = ($row['count'] ?? 0) > 0;

            $stmt = $db->prepare("SELECT status FROM friend_requests WHERE (sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?) ORDER BY updated_at DESC LIMIT 1");
            $stmt->execute([$currentUserId, $userId, $userId, $currentUserId]);
            $request = $stmt->fetch(PDO::FETCH_ASSOC);
            if ($request) {
                $userData['friend_request_status'] = $request['status'];
            }
        }

        return ['status' => 'success', 'message' => 'Profile retrieved', 'data' => $userData];
    }

    private function updateProfile($db, $input)
    {
        $token = getAuthUser();
        if (!$token) {
            sendResponse('error', 'Authentication required', null, 401);
        }

        $user = verifyToken($db, $token);
        if (!$user) {
            sendResponse('error', 'Invalid or expired token', null, 401);
        }

        $data = array_merge($input, $_POST);

        $errors = validateInput($data, ['name', 'username']);
        if (!empty($errors)) {
            sendResponse('error', 'Validation failed', $errors, 400);
        }

        $name = $data['name'];
        $username = $data['username'];
        $whatsapp = $data['whatsapp'] ?? null;
        $gender = $data['gender'] ?? null;
        $city = $data['city'] ?? null;
        $favoriteSport = $data['favorite_sport'] ?? null;
        $latitude = isset($data['latitude']) ? (float)$data['latitude'] : null;
        $longitude = isset($data['longitude']) ? (float)$data['longitude'] : null;

        $stmt = $db->prepare("SELECT COUNT(*) as count FROM users WHERE username = ? AND id != ?");
        $stmt->execute([$username, $user['id']]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        if (($row['count'] ?? 0) > 0) {
            sendResponse('error', 'Username already taken', null, 409);
        }

        $photo = $user['photo'];
        if (isset($_FILES['photo'])) {
            $uploaded = uploadFile($_FILES['photo'], __DIR__ . '/../../uploads/', 'profile');
            if ($uploaded) {
                if ($photo !== 'default.jpg') {
                    $oldFile = __DIR__ . '/../../uploads/' . $photo;
                    if (file_exists($oldFile)) {
                        unlink($oldFile);
                    }
                }
                $photo = $uploaded;
            }
        }

        $stmt = $db->prepare("UPDATE users SET name = ?, username = ?, whatsapp = ?, gender = ?, city = ?, favorite_sport = ?, photo = ?, latitude = ?, longitude = ?, location_updated_at = NOW() WHERE id = ?");
        $stmt->execute([$name, $username, $whatsapp, $gender, $city, $favoriteSport, $photo, $latitude, $longitude, $user['id']]);

        $stmt = $db->prepare("SELECT id, uid, name, username, email, whatsapp, gender, city, photo, favorite_sport, latitude, longitude, status, last_seen, created_at FROM users WHERE id = ?");
        $stmt->execute([$user['id']]);
        $updatedUser = $stmt->fetch(PDO::FETCH_ASSOC);

        return ['status' => 'success', 'message' => 'Profile updated', 'data' => $updatedUser];
    }
}
