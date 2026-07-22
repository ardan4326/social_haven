-- Add latitude/longitude to users for nearby user feature
ALTER TABLE users ADD COLUMN latitude DECIMAL(10, 8) DEFAULT NULL AFTER city;
ALTER TABLE users ADD COLUMN longitude DECIMAL(11, 8) DEFAULT NULL AFTER latitude;
ALTER TABLE users ADD COLUMN location_updated_at TIMESTAMP NULL DEFAULT NULL AFTER longitude;

CREATE INDEX idx_users_location ON users(latitude, longitude);
