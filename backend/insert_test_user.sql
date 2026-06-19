-- ============================================================
-- Insert User Test untuk SportMate
-- Login: test@email.com / 123456
-- ============================================================

INSERT INTO users (uid, name, username, email, password, whatsapp, gender, city, photo, favorite_sport, status, created_at)
VALUES (
  'user_test_001',
  'Test User',
  'testuser',
  'test@email.com',
  '$2y$10$C.BSZNwHJZ5fYpCZgCTFwOaMzyTb7F3xYgGqQI.8I5rggo8XZkKFG',
  '081234567890',
  'Laki-laki',
  'Jakarta',
  'default.jpg',
  'Futsal',
  'online',
  NOW()
)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  whatsapp = VALUES(whatsapp),
  city = VALUES(city);
