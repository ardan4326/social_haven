<?php
class forgot_passwordHandler {
    public function handle($method, $input) {
        if ($method !== 'POST') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $errors = validateInput($input, ['email']);
        if (!empty($errors)) {
            sendResponse('error', implode(', ', $errors), null, 400);
        }

        $email = trim($input['email']);

        $db = (new Database())->getConnection();

        $stmt = $db->prepare("SELECT id FROM users WHERE email = ?");
        $stmt->execute([$email]);
        $user = $stmt->fetch();

        if (!$user) {
            return [
                'status' => 'success',
                'message' => 'If the email exists, a reset code has been sent'
            ];
        }

        $this->createPasswordResetsTable($db);

        $code = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        $expiresAt = date('Y-m-d H:i:s', strtotime('+15 minutes'));

        $stmt = $db->prepare("DELETE FROM password_resets WHERE email = ?");
        $stmt->execute([$email]);

        $stmt = $db->prepare("INSERT INTO password_resets (email, code, expires_at) VALUES (?, ?, ?)");
        $stmt->execute([$email, $code, $expiresAt]);

        return [
            'status' => 'success',
            'message' => 'If the email exists, a reset code has been sent'
        ];
    }

    private function createPasswordResetsTable($db) {
        $db->exec("CREATE TABLE IF NOT EXISTS password_resets (
            id INT AUTO_INCREMENT PRIMARY KEY,
            email VARCHAR(100) NOT NULL,
            code VARCHAR(6) NOT NULL,
            expires_at TIMESTAMP NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            INDEX idx_email (email)
        )");
    }
}
