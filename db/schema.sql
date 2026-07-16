-- Create database if not exists
CREATE DATABASE IF NOT EXISTS skilltimebank;
USE skilltimebank;
-- Drop tables if they exist to start fresh
DROP TABLE IF EXISTS wallet_transactions;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS user_skills;
DROP TABLE IF EXISTS users;
-- 1. Users Table
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    credits DECIMAL(10, 2) DEFAULT 5.00,
    escrow DECIMAL(10, 2) DEFAULT 0.00,
    rating DECIMAL(3, 2) DEFAULT 0.00,
    status VARCHAR(20) DEFAULT 'Available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- 2. User Skills Table (Offered and Wanted badges)
CREATE TABLE user_skills (
    user_id INT NOT NULL,
    skill_name VARCHAR(50) NOT NULL,
    skill_type VARCHAR(10) NOT NULL,
    -- 'OFFERED' or 'WANTED'
    PRIMARY KEY (user_id, skill_name, skill_type),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
-- 3. Bookings Table (Session Requests)
CREATE TABLE bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    requester_id INT NOT NULL,
    -- Student requesting session
    provider_id INT NOT NULL,
    -- Teacher providing skill
    skill_title VARCHAR(100) NOT NULL,
    booking_date DATE NOT NULL,
    duration_hours INT NOT NULL,
    credits_cost DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING',
    -- 'PENDING', 'ACCEPTED', 'DECLINED', 'COMPLETED'
    notes TEXT,
    verification_pin VARCHAR(6) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (requester_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (provider_id) REFERENCES users(id) ON DELETE CASCADE
);
-- 4. Wallet Transactions Table (Ledger)
CREATE TABLE wallet_transactions (
    id VARCHAR(30) PRIMARY KEY,
    -- e.g., TXN-10023
    subject VARCHAR(150) NOT NULL,
    sender_id INT,
    -- NULL if platform escrow / system welcome bonus
    receiver_id INT,
    -- NULL if platform escrow
    amount DECIMAL(10, 2) NOT NULL,
    txn_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE
    SET NULL,
        FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE
    SET NULL
);