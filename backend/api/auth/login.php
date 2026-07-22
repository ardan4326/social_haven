<?php
class loginHandler {
    public function handle($method, $input) {
        if ($method !== 'POST') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $errors = validateInput($input, ['email', 'password']);
        if (!empty($errors)) {
            sendResponse('error', implode(', ', $errors), null, 400);
        }

        $email = trim($input['email']);
        $password = $input['password'];
        $rememberMe = isset($input['remember_me']) ? filter_var($input['remember_me'], FILTER_VALIDATE_BOOLEAN) : false;

        $db = (new Database())->getConnection();

        $stmt = $db->prepare("SELECT * FROM users WHERE email = ?");
        $stmt->execute([$email]);
        $user = $stmt->fetch();

        if (!$user || !password_verify($password, $user['password'])) {
            sendResponse('error', 'Invalid email or password', null, 401);
        }

        $token = generateToken();
        $days = $rememberMe ? 30 : 7;
        $expiresAt = date('Y-m-d H:i:s', strtotime("+{$days} days"));

        $stmt = $db->prepare("INSERT INTO remember_tokens (user_id, token, expires_at) VALUES (?, ?, ?)");
        $stmt->execute([$user['id'], $token, $expiresAt]);

        $stmt = $db->prepare("UPDATE users SET status = 'online', last_seen = NOW() WHERE id = ?");
        $stmt->execute([$user['id']]);

        $stmt = $db->prepare("SELECT id, uid, name, username, email, whatsapp, gender, city, photo, favorite_sport, status, last_seen, created_at FROM users WHERE id = ?");
        $stmt->execute([$user['id']]);
        $userData = $stmt->fetch();

        return [
            'status' => 'success',
            'message' => 'Login successful',
            'data' => [
                'user' => $userData,
                'token' => $token
            ]
        ];
    }
}
