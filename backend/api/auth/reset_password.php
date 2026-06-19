<?php
class reset_passwordHandler {
    public function handle($method, $input) {
        if ($method !== 'POST') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $errors = validateInput($input, ['email', 'code', 'new_password', 'confirm_password']);
        if (!empty($errors)) {
            sendResponse('error', implode(', ', $errors), null, 400);
        }

        $email = trim($input['email']);
        $code = trim($input['code']);
        $newPassword = $input['new_password'];
        $confirmPassword = $input['confirm_password'];

        if ($newPassword !== $confirmPassword) {
            sendResponse('error', 'Passwords do not match', null, 400);
        }

        if (strlen($newPassword) < 6) {
            sendResponse('error', 'Password must be at least 6 characters', null, 400);
        }

        $db = (new Database())->getConnection();

        $stmt = $db->prepare("SELECT * FROM password_resets WHERE email = ? AND code = ? AND expires_at > NOW() ORDER BY created_at DESC LIMIT 1");
        $stmt->execute([$email, $code]);
        $reset = $stmt->fetch();

        if (!$reset) {
            sendResponse('error', 'Invalid or expired reset code', null, 400);
        }

        $hashedPassword = password_hash($newPassword, PASSWORD_BCRYPT);
        $stmt = $db->prepare("UPDATE users SET password = ? WHERE email = ?");
        $stmt->execute([$hashedPassword, $email]);

        $stmt = $db->prepare("DELETE FROM password_resets WHERE email = ?");
        $stmt->execute([$email]);

        $stmt = $db->prepare("DELETE FROM remember_tokens WHERE user_id = (SELECT id FROM users WHERE email = ?)");
        $stmt->execute([$email]);

        return [
            'status' => 'success',
            'message' => 'Password has been reset successfully'
        ];
    }
}
