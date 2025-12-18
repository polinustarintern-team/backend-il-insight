-- ===========================================================================
-- IL Insight Database Schema
-- Versi: 1.0
-- Untuk digunakan di phpMyAdmin
-- ===========================================================================

-- Buat Database
CREATE DATABASE IF NOT EXISTS `il_insight_db` 
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `il_insight_db`;

-- ===========================================================================
-- TABEL: users
-- Menyimpan data semua pengguna (Admin, Mentor, Manajemen)
-- ===========================================================================
CREATE TABLE `users` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `username` VARCHAR(50) NOT NULL UNIQUE,
    `email` VARCHAR(100) NOT NULL UNIQUE,
    `password` VARCHAR(255) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `role` ENUM('admin', 'mentor', 'manajemen') NOT NULL DEFAULT 'mentor',
    `division` VARCHAR(100) DEFAULT NULL,
    `position` VARCHAR(100) DEFAULT NULL,
    `status` ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    `avatar_url` VARCHAR(255) DEFAULT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: batches
-- Menyimpan data batch untuk pengelompokan user
-- ===========================================================================
CREATE TABLE `batches` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(50) NOT NULL,
    `description` TEXT DEFAULT NULL,
    `start_date` DATE DEFAULT NULL,
    `end_date` DATE DEFAULT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: user_batches
-- Relasi many-to-many antara users dan batches
-- ===========================================================================
CREATE TABLE `user_batches` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `user_id` INT NOT NULL,
    `batch_id` INT NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`batch_id`) REFERENCES `batches`(`id`) ON DELETE CASCADE,
    UNIQUE KEY `unique_user_batch` (`user_id`, `batch_id`)
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: forms
-- Menyimpan formulir feedback yang dibuat oleh admin
-- ===========================================================================
CREATE TABLE `forms` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(255) NOT NULL,
    `description` TEXT DEFAULT NULL,
    `type` ENUM('mentor_to_mentor', 'mentor_to_management', 'management_to_mentor', 'management_to_management') NOT NULL,
    `status` ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
    `created_by` INT NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: questions
-- Menyimpan pertanyaan dalam setiap form
-- ===========================================================================
CREATE TABLE `questions` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `form_id` INT NOT NULL,
    `text` TEXT NOT NULL,
    `type` ENUM('multiple_choice', 'text', 'rating', 'checkbox') NOT NULL DEFAULT 'multiple_choice',
    `is_required` BOOLEAN NOT NULL DEFAULT FALSE,
    `order` INT NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`form_id`) REFERENCES `forms`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: question_options
-- Menyimpan opsi jawaban untuk pertanyaan multiple choice/checkbox
-- ===========================================================================
CREATE TABLE `question_options` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `question_id` INT NOT NULL,
    `text` VARCHAR(255) NOT NULL,
    `order` INT NOT NULL DEFAULT 0,
    FOREIGN KEY (`question_id`) REFERENCES `questions`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: feedback_sessions
-- Menyimpan sesi feedback yang dilakukan user terhadap user lain
-- ===========================================================================
CREATE TABLE `feedback_sessions` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `form_id` INT NOT NULL,
    `giver_id` INT NOT NULL COMMENT 'User yang memberikan feedback',
    `receiver_id` INT NOT NULL COMMENT 'User yang menerima feedback',
    `batch_id` INT DEFAULT NULL,
    `status` ENUM('pending', 'submitted', 'reviewed') NOT NULL DEFAULT 'pending',
    `submitted_at` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`form_id`) REFERENCES `forms`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`giver_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`receiver_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`batch_id`) REFERENCES `batches`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: feedback_responses
-- Menyimpan jawaban untuk setiap pertanyaan dalam sesi feedback
-- ===========================================================================
CREATE TABLE `feedback_responses` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `session_id` INT NOT NULL,
    `question_id` INT NOT NULL,
    `answer_text` TEXT DEFAULT NULL COMMENT 'Untuk tipe text/essay',
    `selected_option_id` INT DEFAULT NULL COMMENT 'Untuk multiple choice',
    `rating_value` INT DEFAULT NULL COMMENT 'Untuk tipe rating (1-5)',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`session_id`) REFERENCES `feedback_sessions`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`question_id`) REFERENCES `questions`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`selected_option_id`) REFERENCES `question_options`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: ai_analysis
-- Menyimpan hasil analisis AI untuk setiap feedback session
-- ===========================================================================
CREATE TABLE `ai_analysis` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `session_id` INT NOT NULL,
    `sentiment` ENUM('positive', 'neutral', 'negative') DEFAULT NULL,
    `overall_score` DECIMAL(3,2) DEFAULT NULL COMMENT 'Skor 0.00 - 5.00',
    `summary` TEXT DEFAULT NULL,
    `raw_analysis` JSON DEFAULT NULL COMMENT 'Data mentah dari API AI',
    `analyzed_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`session_id`) REFERENCES `feedback_sessions`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ===========================================================================
-- TABEL: user_scores
-- Menyimpan skor agregat per user per kategori (untuk summary)
-- ===========================================================================
CREATE TABLE `user_scores` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `user_id` INT NOT NULL,
    `batch_id` INT DEFAULT NULL,
    `category` VARCHAR(50) NOT NULL COMMENT 'e.g. Communication, Teamwork',
    `score` DECIMAL(3,2) NOT NULL COMMENT 'Skor 0.00 - 5.00',
    `total_feedbacks` INT NOT NULL DEFAULT 0,
    `followed_up` BOOLEAN NOT NULL DEFAULT FALSE,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`batch_id`) REFERENCES `batches`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ===========================================================================
-- DATA AWAL: INSERT USER DUMMY
-- ===========================================================================
INSERT INTO `users` (`username`, `email`, `password`, `name`, `role`, `division`, `position`, `status`) VALUES
('admin', 'admin@ilinsight.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Super Admin', 'admin', 'IT', 'System Administrator', 'active'),
('mentor', 'mentor@ilinsight.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Walid (Mentor)', 'mentor', 'Tech Web Development', 'Senior Mentor', 'active'),
('manajemen', 'manajemen@ilinsight.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Dewi (Manajemen)', 'manajemen', 'Management', 'Manager', 'active');
-- Password untuk semua: password123

-- ===========================================================================
-- DATA AWAL: INSERT BATCH DUMMY
-- ===========================================================================
INSERT INTO `batches` (`name`, `description`) VALUES
('Batch 8', 'Batch 8 Infinite Learning 2024'),
('Batch 9', 'Batch 9 Infinite Learning 2024');

-- ===========================================================================
-- SELESAI
-- ===========================================================================
