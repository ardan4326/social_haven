<?php
class logoutHandler {
    public function handle($method, $input) {
        if ($method !== 'POST') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $token = getAuthUser();
        if (!$token) {
            sendResponse('error', 'No token provided', null, 401);
        }

        $db = (new Database())->getConnection();

        $stmt = $db->prepare("SELECT user_id FROM remember_tokens WHERE token = ?");
        $stmt->execute([$token]);
        $row = $stmt->fetch();

        if ($row) {
            $stmt = $db->prepare("UPDATE users SET status = 'offline', last_seen = NOW() WHERE id = ?");
            $stmt->execute([$row['user_id']]);
        }

        $stmt = $db->prepare("DELETE FROM remember_tokens WHERE token = ?");
        $stmt->execute([$token]);

        return [
            'status' => 'success',
            'message' => 'Logged out successfully'
        ];
    }
}
