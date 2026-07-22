-- MIGRATION: Fix chats and messages table structure to match backend PHP
-- Run this script to update your database from the old structure to the new correct structure
-- Backup your database BEFORE running this!

-- Step 1: Backup existing data from chats
CREATE TABLE chats_backup AS SELECT * FROM chats;
CREATE TABLE messages_backup AS SELECT * FROM messages;

-- Step 2: Drop old tables (and their constraints)
ALTER TABLE messages DROP FOREIGN KEY messages_ibfk_1;
ALTER TABLE chats DROP FOREIGN KEY chats_ibfk_1;
ALTER TABLE chats DROP FOREIGN KEY chats_ibfk_2;

DROP TABLE messages;
DROP TABLE chats;

-- Step 3: Create new chats table with correct structure
CREATE TABLE chats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user1_id INT NOT NULL,
    user2_id INT NOT NULL,
    last_message TEXT,
    last_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user1_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (user2_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_chat (user1_id, user2_id)
);

-- Step 4: Create new messages table with correct structure
CREATE TABLE messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    chat_id INT NOT NULL,
    sender_id INT NOT NULL,
    receiver_id INT NOT NULL,
    text TEXT,
    image VARCHAR(500),
    is_read TINYINT(1) DEFAULT 0,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (chat_id) REFERENCES chats(id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Step 5: Add indexes for performance
CREATE INDEX idx_chats_users ON chats(user1_id, user2_id);
CREATE INDEX idx_messages_chat ON messages(chat_id);
CREATE INDEX idx_messages_sender ON messages(sender_id);

-- Migration complete!
-- Backup tables: chats_backup, messages_backup (you can delete after verifying)
