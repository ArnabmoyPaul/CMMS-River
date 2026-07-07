-- CMMS RIVER — MySQL 8.0 schema + seed. Safe to re-run (IF NOT EXISTS / INSERT IGNORE).
CREATE DATABASE IF NOT EXISTS cmms_river CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cmms_river;

CREATE TABLE IF NOT EXISTS shelters (
    id INT PRIMARY KEY AUTO_INCREMENT,
    shelter_code VARCHAR(20) UNIQUE NOT NULL,
    shelter_name VARCHAR(255),
    district VARCHAR(100),
    division VARCHAR(100),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    status ENUM('active','inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_search (shelter_code, shelter_name)
);

CREATE TABLE IF NOT EXISTS major_tasks (
    id INT PRIMARY KEY AUTO_INCREMENT,
    task_name VARCHAR(255) NOT NULL,
    task_code VARCHAR(50),
    display_order INT DEFAULT 0,
    status ENUM('active','inactive') DEFAULT 'active'
);

CREATE TABLE IF NOT EXISTS sub_tasks (
    id INT PRIMARY KEY AUTO_INCREMENT,
    major_task_id INT NOT NULL,
    sub_task_name VARCHAR(255) NOT NULL,
    sub_task_code VARCHAR(50),
    display_order INT DEFAULT 0,
    FOREIGN KEY (major_task_id) REFERENCES major_tasks(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    full_name VARCHAR(100),
    pin_hash VARCHAR(255),
    role ENUM('field_engineer','supervisor','admin') DEFAULT 'field_engineer',
    last_login TIMESTAMP NULL,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS reports (
    id INT PRIMARY KEY AUTO_INCREMENT,
    report_uuid VARCHAR(36) UNIQUE NOT NULL,
    user_id VARCHAR(50) NOT NULL,
    shelter_code VARCHAR(20) NOT NULL,
    major_task_id INT NOT NULL,
    comments TEXT,
    status ENUM('draft','submitted','synced') DEFAULT 'submitted',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    synced_at TIMESTAMP NULL,
    device_info VARCHAR(255),
    FOREIGN KEY (shelter_code) REFERENCES shelters(shelter_code),
    FOREIGN KEY (major_task_id) REFERENCES major_tasks(id)
);

CREATE TABLE IF NOT EXISTS report_sub_tasks (
    id INT PRIMARY KEY AUTO_INCREMENT,
    report_id INT NOT NULL,
    sub_task_id INT NOT NULL,
    FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE,
    FOREIGN KEY (sub_task_id) REFERENCES sub_tasks(id),
    UNIQUE KEY unique_report_subtask (report_id, sub_task_id)
);

CREATE TABLE IF NOT EXISTS photos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    report_id INT NOT NULL,
    photo_url VARCHAR(500) NOT NULL,
    caption VARCHAR(255),
    local_path VARCHAR(500),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    uploaded_at TIMESTAMP NULL,
    FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS hq_comments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    report_uuid VARCHAR(36) NOT NULL,
    comment TEXT NOT NULL,
    commented_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN DEFAULT FALSE
);

-- ============ SEED DATA ============

INSERT IGNORE INTO major_tasks (id, task_name, display_order) VALUES
(1,  'Preparation of Building Works', 1),
(2,  'Preparation of Road Works', 2),
(3,  'Shelter Site Improvement', 3),
(4,  'Initial Work', 4),
(5,  'Site Handover to Contractor', 5),
(6,  'Super Structure Works - GF', 6),
(7,  'Sub Structure', 7),
(8,  'Super Structure Works - FF', 8),
(9,  'Super Structure Works - SF', 9),
(10, 'Super Structure Works - Third Floor', 10),
(11, 'Super Structure Works - Roof', 11),
(12, 'Concrete Works Others', 12),
(13, 'Finishing Works', 13),
(14, 'Electrical Works', 14),
(15, 'Plumbing Works', 15),
(16, 'Furniture Works', 16);

INSERT IGNORE INTO sub_tasks (id, major_task_id, sub_task_name, display_order) VALUES
(1,  1, 'Existing Site Scenario', 1),
(2,  1, 'Site of Proposed Flood Shelter', 2),
(3,  1, 'Building or Objects to be dismantled', 3),
(4,  1, 'Connecting Road', 4),
(5,  1, 'Location of Temporary Tin Shed School', 5),
(6,  1, 'Location of Labor Shed with Toilet', 6),
(7,  1, 'Location of Materials Store room', 7),
(8,  1, 'Location of site Office with Toilet', 8),
(9,  1, 'Sub Soil Investigation Pictures', 9),
(10, 1, 'Ponds and ditch to be filled with palisading works', 10),
(11, 1, 'Tree overhead Electrical', 11);

INSERT IGNORE INTO shelters (id, shelter_code, shelter_name, district, division) VALUES
(1, 'GOP-002',  'Gopalganj Flood Shelter 2',   'Gopalganj',  'Dhaka'),
(2, 'GOP-003',  'Gopalganj Flood Shelter 3',   'Gopalganj',  'Dhaka'),
(3, 'GOP-004',  'Gopalganj Flood Shelter 4',   'Gopalganj',  'Dhaka'),
(4, 'GOP-005',  'Gopalganj Flood Shelter 5',   'Gopalganj',  'Dhaka'),
(5, 'FEP292',   'Faridpur Flood Shelter 292',  'Faridpur',   'Dhaka'),
(6, 'FEP293',   'Faridpur Flood Shelter 293',  'Faridpur',   'Dhaka'),
(7, 'BP120',    'Bhola Flood Shelter 120',     'Bhola',      'Barishal'),
(8, 'CTGP1201', 'Chattogram Flood Shelter 1201', 'Chattogram', 'Chattogram');

-- Demo login: mis.river / PIN 1234 (bcrypt hash injected by setup)
INSERT IGNORE INTO users (id, username, full_name, pin_hash, role) VALUES
(1, 'mis.river', 'Arnob Moy Paul', '$2b$10$Ge62M/knb99MgLBbWwXqqO9SvKmlJpK184ywAxvnVl5N2tanVRyvi', 'field_engineer');
