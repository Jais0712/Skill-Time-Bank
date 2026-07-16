USE skilltimebank;
-- Clear previous data
DELETE FROM wallet_transactions;
DELETE FROM bookings;
DELETE FROM user_skills;
DELETE FROM users;
-- Insert Users
-- Ajay (ID 1 - Replaced Alice)
INSERT INTO users (
        id,
        username,
        full_name,
        email,
        password,
        credits,
        escrow,
        rating,
        status,
        created_at
    )
VALUES (
        1,
        'ajay',
        'Ajay',
        'ajay25@gmail.com',
        'ajay25',
        3.00,
        0.00,
        4.80,
        'Available',
        '2026-07-01 10:00:00'
    );
-- Pooja (ID 2 - Replaced harsh)
INSERT INTO users (
        id,
        username,
        full_name,
        email,
        password,
        credits,
        escrow,
        rating,
        status,
        created_at
    )
VALUES (
        2,
        'pooja',
        'Pooja',
        'pooja10@gmail.com',
        'pooja10',
        5.00,
        0.00,
        0.00,
        'Available',
        '2026-07-02 11:00:00'
    );
-- Brindha (ID 3 - Replaced Hiya)
INSERT INTO users (
        id,
        username,
        full_name,
        email,
        password,
        credits,
        escrow,
        rating,
        status,
        created_at
    )
VALUES (
        3,
        'brindha',
        'Brindha',
        'brindha15@gmail.com',
        'brindha15',
        6.00,
        0.00,
        0.00,
        'Available',
        '2026-07-03 12:00:00'
    );
-- Jai Shree (ID 4 - Replaced Jays / jay)
INSERT INTO users (
        id,
        username,
        full_name,
        email,
        password,
        credits,
        escrow,
        rating,
        status,
        created_at
    )
VALUES (
        4,
        'jaishree',
        'Jai Shree',
        'jaishree01@gmail.com',
        'jaishree01',
        7.00,
        0.00,
        0.00,
        'Available',
        '2026-07-04 13:00:00'
    );
-- Koushika (ID 5 - Replaced Ayush Thakkar)
INSERT INTO users (
        id,
        username,
        full_name,
        email,
        password,
        credits,
        escrow,
        rating,
        status,
        created_at
    )
VALUES (
        5,
        'koushika',
        'Koushika',
        'koushika11@gmail.com',
        'koushika11',
        3.00,
        0.00,
        0.00,
        'Available',
        '2026-07-05 14:00:00'
    );
-- Swetha (ID 6 - Replaced Heer Trivedi)
INSERT INTO users (
        id,
        username,
        full_name,
        email,
        password,
        credits,
        escrow,
        rating,
        status,
        created_at
    )
VALUES (
        6,
        'swetha',
        'Swetha',
        'swetha23@gmail.com',
        'swetha23',
        5.00,
        0.00,
        0.00,
        'Available',
        '2026-07-06 15:00:00'
    );
-- Insert User Skills Badges
-- Ajay
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (1, 'Arduino & Breadboard', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (1, 'Photoshop', 'WANTED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (1, 'Python', 'WANTED');
-- Pooja
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (2, 'Tailwind css', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (2, 'Js', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (2, 'Java', 'WANTED');
-- Brindha
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (3, 'Python', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (3, 'Js', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (3, 'English', 'WANTED');
-- Jays
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (4, 'React', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (4, 'Js', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (4, 'Python', 'WANTED');
-- Koushika
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (5, 'Python', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (5, 'Js', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (5, 'React Native', 'WANTED');
-- Swetha
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (6, 'Python', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (6, 'Js', 'OFFERED');
INSERT INTO user_skills (user_id, skill_name, skill_type)
VALUES (6, 'Public Speaking', 'WANTED');
-- Insert Bookings (Requests)
-- 1. Jai Shree requests Arduino Circuit Basics from Ajay (Incoming for Ajay)
INSERT INTO bookings (
        id,
        requester_id,
        provider_id,
        skill_title,
        booking_date,
        duration_hours,
        credits_cost,
        status,
        notes
    )
VALUES (
        1,
        4,
        1,
        'Arduino Circuit Basics',
        '2026-07-16',
        2,
        2.00,
        'PENDING',
        'Hey Ajay, can you help me set up an Arduino breadboard configuration?'
    );
-- 2. Ajay requests Photoshop & Editing Foundations from Pooja (Outgoing for Ajay, Pending)
INSERT INTO bookings (
        id,
        requester_id,
        provider_id,
        skill_title,
        booking_date,
        duration_hours,
        credits_cost,
        status,
        notes
    )
VALUES (
        2,
        1,
        2,
        'Photoshop & Editing Foundations',
        '2026-07-18',
        2,
        2.00,
        'PENDING',
        'Hi Pooja! Id love to learn standard photo layouts in Photoshop.'
    );
-- 3. Ajay requested Python Automation Basics from Brindha (Outgoing for Ajay, Completed)
INSERT INTO bookings (
        id,
        requester_id,
        provider_id,
        skill_title,
        booking_date,
        duration_hours,
        credits_cost,
        status,
        notes
    )
VALUES (
        3,
        1,
        3,
        'Python Automation Basics',
        '2026-07-12',
        1,
        1.00,
        'COMPLETED',
        'HI Brindha! Can we review simple automation scripts?'
    );
-- Insert Transactions (Ledger)
-- 1. Welcome Bonus for Ajay
INSERT INTO wallet_transactions (
        id,
        subject,
        sender_id,
        receiver_id,
        amount,
        txn_date
    )
VALUES (
        'TXN-00001',
        'System Welcome Bonus',
        NULL,
        1,
        3.00,
        '2026-07-01'
    );
-- 2. Welcome Bonus for Jai Shree
INSERT INTO wallet_transactions (
        id,
        subject,
        sender_id,
        receiver_id,
        amount,
        txn_date
    )
VALUES (
        'TXN-00002',
        'System Welcome Bonus',
        NULL,
        4,
        7.00,
        '2026-07-04'
    );
-- 3. Credits paid by Ajay to Brindha
INSERT INTO wallet_transactions (
        id,
        subject,
        sender_id,
        receiver_id,
        amount,
        txn_date
    )
VALUES (
        'TXN-10023',
        'Python Automation Basics',
        1,
        3,
        1.00,
        '2026-07-12'
    );