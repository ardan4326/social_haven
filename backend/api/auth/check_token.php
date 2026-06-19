<?php
class check_tokenHandler {
    public function handle($method, $input) {
        if ($method !== 'GET') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $token = getAuthUser();
        if (!$token) {
            sendResponse('error', 'No token provided', null, 401);
        }

        $db = (new Database())->getConnection();

        $user = verifyToken($db, $token);
        if (!$user) {
            sendResponse('error', 'Invalid or expired token', null, 401);
        }

        $stmt = $db->prepare("SELECT id, uid, name, username, email, whatsapp, gender, city, photo, favorite_sport, status, last_seen, created_at FROM users WHERE id = ?");
        $stmt->execute([$user['id']]);
        $userData = $stmt->fetch();

        return [
            'status' => 'success',
            'message' => 'Token is valid',
            'data' => [
                'user' => $userData
            ]
        ];
    }
}
