CREATE DATABASE IF NOT EXISTS hotel_management
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hotel_management;

CREATE TABLE IF NOT EXISTS users (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(40) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(190) NOT NULL,
    phone VARCHAR(30) NOT NULL DEFAULT '',
    role ENUM('user', 'admin') NOT NULL DEFAULT 'user',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_users_phone (phone),
    INDEX idx_users_email (email)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rooms (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(60) NOT NULL,
    capacity TINYINT UNSIGNED NOT NULL,
    price_per_night DECIMAL(12, 0) NOT NULL,
    description VARCHAR(1000) NOT NULL DEFAULT '',
    status ENUM('AVAILABLE', 'MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_rooms_status_price (status, price_per_night)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bookings (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    room_id INT NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    total_price DECIMAL(14, 0) NOT NULL,
    status ENUM('PENDING', 'CONFIRMED', 'CANCELLED', 'COMPLETED') NOT NULL DEFAULT 'CONFIRMED',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_bookings_room FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE RESTRICT,
    CONSTRAINT chk_booking_dates CHECK (check_out > check_in),
    INDEX idx_booking_room_dates (room_id, status, check_in, check_out),
    INDEX idx_booking_user_created (user_id, created_at)
) ENGINE=InnoDB;

INSERT INTO rooms (name, type, capacity, price_per_night, description, status)
SELECT 'Thông Reo', 'Deluxe Garden', 2, 1850000,
       'Cửa sổ hướng vườn thông, giường queen và góc trà riêng.',
       'AVAILABLE'
WHERE NOT EXISTS (SELECT 1 FROM rooms WHERE name = 'Thông Reo');

INSERT INTO rooms (name, type, capacity, price_per_night, description, status)
SELECT 'Sương Sớm', 'Mountain Suite', 3, 2650000,
       'Suite rộng thoáng với ban công nhìn ra thung lũng.',
       'AVAILABLE'
WHERE NOT EXISTS (SELECT 1 FROM rooms WHERE name = 'Sương Sớm');

INSERT INTO rooms (name, type, capacity, price_per_night, description, status)
SELECT 'Mây Hiên', 'Family Retreat', 4, 3400000,
       'Không gian gia đình ấm cúng, khu tiếp khách tách biệt.',
       'AVAILABLE'
WHERE NOT EXISTS (SELECT 1 FROM rooms WHERE name = 'Mây Hiên');