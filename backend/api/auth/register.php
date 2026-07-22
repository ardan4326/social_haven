<?php
class registerHandler {
    public function handle($method, $input) {
        if ($method !== 'POST') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $fields = ['name', 'username', 'email', 'password', 'confirm_password', 'whatsapp', 'gender', 'city'];
        $errors = validateInput($input, $fields);
        if (!empty($errors)) {
            sendResponse('error', implode(', ', $errors), null, 400);
        }

        $name = trim($input['name']);
        $username = trim($input['username']);
        $email = trim($input['email']);
        $password = $input['password'];
        $confirmPassword = $input['confirm_password'];
        $whatsapp = trim($input['whatsapp']);
        $gender = trim($input['gender']);
        $city = trim($input['city']);

        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            sendResponse('error', 'Invalid email format', null, 400);
        }

        if ($password !== $confirmPassword) {
            sendResponse('error', 'Passwords do not match', null, 400);
        }

        if (strlen($password) < 6) {
            sendResponse('error', 'Password must be at least 6 characters', null, 400);
        }

        $db = (new Database())->getConnection();

        $stmt = $db->prepare("SELECT id FROM users WHERE email = ? OR username = ?");
        $stmt->execute([$email, $username]);
        if ($stmt->fetch()) {
            sendResponse('error', 'Email or username already exists', null, 409);
        }

        $photo = 'default.jpg';
        if (isset($_FILES['photo']) && $_FILES['photo']['error'] === UPLOAD_ERR_OK) {
            $uploaded = uploadFile($_FILES['photo'], __DIR__ . '/../../uploads/', 'user');
            if ($uploaded) {
                $photo = $uploaded;
            }
        }

        $uid = uniqid('user_', true);
        $hashedPassword = password_hash($password, PASSWORD_BCRYPT);
        $stmt = $db->prepare("INSERT INTO users (uid, name, username, email, password, whatsapp, gender, city, photo, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'offline', NOW())");
        $stmt->execute([$uid, $name, $username, $email, $hashedPassword, $whatsapp, $gender, $city, $photo]);
        $userId = $db->lastInsertId();

        $token = generateToken();
        $expiresAt = date('Y-m-d H:i:s', strtotime('+30 days'));
        $stmt = $db->prepare("INSERT INTO remember_tokens (user_id, token, expires_at) VALUES (?, ?, ?)");
        $stmt->execute([$userId, $token, $expiresAt]);

        $stmt = $db->prepare("SELECT id, uid, name, username, email, whatsapp, gender, city, photo, favorite_sport, status, last_seen, created_at FROM users WHERE id = ?");
        $stmt->execute([$userId]);
        $user = $stmt->fetch();

        return [
            'status' => 'success',
            'message' => 'Registration successful',
            'data' => [
                'user' => $user,
                'token' => $token
            ]
        ];
    }
}
