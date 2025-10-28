-- =====================================================
-- MEMORY ZODIAC DUEL GAME - DATABASE SCHEMA
-- =====================================================
-- Note: Game hiện tại sử dụng Hive NoSQL
-- File SQL này chỉ để minh họa cấu trúc database
-- =====================================================

-- Tạo database
CREATE DATABASE IF NOT EXISTS memory_zodiac_duel;
USE memory_zodiac_duel;

-- =====================================================
-- BẢNG USERS - Quản lý tài khoản người dùng
-- =====================================================
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    role ENUM('admin', 'player') DEFAULT 'player',
    
    -- Audio Settings
    sound_enabled BOOLEAN DEFAULT TRUE,
    music_enabled BOOLEAN DEFAULT TRUE,
    haptic_enabled BOOLEAN DEFAULT TRUE,
    
    -- Volume Settings (0.0 - 1.0)
    master_volume DECIMAL(3,2) DEFAULT 1.0,
    effects_volume DECIMAL(3,2) DEFAULT 1.0,
    music_volume DECIMAL(3,2) DEFAULT 1.0,
    ambient_volume DECIMAL(3,2) DEFAULT 1.0,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL
);

-- =====================================================
-- BẢNG APP_SETTINGS - Cài đặt ứng dụng
-- =====================================================
CREATE TABLE app_settings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    setting_key VARCHAR(50) UNIQUE NOT NULL,
    setting_value TEXT,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- =====================================================
-- DỮ LIỆU MẶC ĐỊNH
-- =====================================================

-- Tạo tài khoản admin mặc định
INSERT INTO users (username, password, role, created_at) VALUES 
('admin', 'admin123', 'admin', CURRENT_TIMESTAMP);

-- Cài đặt ứng dụng mặc định
INSERT INTO app_settings (setting_key, setting_value, description) VALUES
('app_version', '1.0.0', 'Phiên bản ứng dụng'),
('first_launch', 'false', 'Đã khởi chạy lần đầu'),
('default_theme', 'light', 'Theme mặc định'),
('default_language', 'vi', 'Ngôn ngữ mặc định');

-- =====================================================
-- SAMPLE DATA - Dữ liệu mẫu
-- =====================================================

-- Thêm một số user mẫu
INSERT INTO users (username, password, role, master_volume, effects_volume) VALUES
('duy', '123duy', 'player', 0.8, 0.9),
('phat', 'phat456', 'player', 0.6, 0.7),
('dung', 'dung789', 'player', 1.0, 0.8),
('hao', 'hao123', 'player', 0.9, 1.0);

-- =====================================================
-- INDEXES - Tối ưu hiệu suất
-- =====================================================

-- Index cho username (đăng nhập nhanh)
CREATE INDEX idx_users_username ON users(username);

-- Index cho role (phân quyền nhanh)
CREATE INDEX idx_users_role ON users(role);

-- Index cho setting_key
CREATE INDEX idx_settings_key ON app_settings(setting_key);

-- =====================================================
-- QUERIES MẪU - Các truy vấn thường dùng
-- =====================================================

-- Lấy danh sách tất cả players
SELECT username, created_at, last_login 
FROM users 
WHERE role = 'player' 
ORDER BY created_at DESC;

-- Đếm số user theo role
SELECT role, COUNT(*) as count 
FROM users 
GROUP BY role;

-- Tìm user có volume cao nhất
SELECT username, master_volume 
FROM users 
WHERE role = 'player' 
ORDER BY master_volume DESC 
LIMIT 5;

-- Lấy settings của user
SELECT username, sound_enabled, music_enabled, master_volume
FROM users 
WHERE username = 'duy';

-- Đăng nhập user
SELECT id, username, role 
FROM users 
WHERE username = ? AND password = ?;

-- Đăng ký user mới
INSERT INTO users (username, password, role) 
VALUES (?, ?, 'player');

-- Cập nhật settings user
UPDATE users 
SET master_volume = ?, effects_volume = ?, music_volume = ?
WHERE id = ?;

-- Xóa user (admin only)
DELETE FROM users 
WHERE id = ? AND role = 'player';

-- Lấy tất cả settings
SELECT setting_key, setting_value 
FROM app_settings;

-- =====================================================
-- NOTES
-- =====================================================
/*
1. Database này chỉ chứa user management data
2. Game data (thẻ bài, scores) KHÔNG lưu database
3. Zodiac data được hardcode trong Flutter code
4. Game sessions là temporary, không persistent
5. Hive NoSQL hiện tại đơn giản hơn SQL này

MAPPING VỚI HIVE:
- users table → users.hive box
- app_settings table → settings.hive box
- Mỗi row → key-value pair trong Hive
- SQL queries → HiveHelper methods
*/