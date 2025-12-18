-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Dec 18, 2025 at 07:35 PM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `il_insight_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `ai_analysis`
--

CREATE TABLE `ai_analysis` (
  `id` int(11) NOT NULL,
  `session_id` int(11) NOT NULL,
  `sentiment` enum('positive','neutral','negative') DEFAULT NULL,
  `overall_score` decimal(3,2) DEFAULT NULL COMMENT 'Skor 0.00 - 5.00',
  `summary` text DEFAULT NULL,
  `raw_analysis` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'Data mentah dari API AI' CHECK (json_valid(`raw_analysis`)),
  `analyzed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `batches`
--

CREATE TABLE `batches` (
  `id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `description` text DEFAULT NULL,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `batches`
--

INSERT INTO `batches` (`id`, `name`, `description`, `start_date`, `end_date`, `created_at`) VALUES
(1, 'Batch 8', 'Batch 8 Infinite Learning 2024', NULL, NULL, '2025-12-18 15:41:01'),
(2, 'Batch 9', 'Batch 9 Infinite Learning 2024', NULL, NULL, '2025-12-18 15:41:01');

-- --------------------------------------------------------

--
-- Table structure for table `feedback_responses`
--

CREATE TABLE `feedback_responses` (
  `id` int(11) NOT NULL,
  `session_id` int(11) NOT NULL,
  `question_id` int(11) NOT NULL,
  `answer_text` text DEFAULT NULL COMMENT 'Untuk tipe text/essay',
  `selected_option_id` int(11) DEFAULT NULL COMMENT 'Untuk multiple choice',
  `rating_value` int(11) DEFAULT NULL COMMENT 'Untuk tipe rating (1-5)',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `feedback_responses`
--

INSERT INTO `feedback_responses` (`id`, `session_id`, `question_id`, `answer_text`, `selected_option_id`, `rating_value`, `created_at`) VALUES
(25, 3, 37, '5', NULL, NULL, '2025-12-18 18:06:06'),
(26, 3, 38, '5', NULL, NULL, '2025-12-18 18:06:06'),
(27, 3, 39, '5', NULL, NULL, '2025-12-18 18:06:06'),
(28, 3, 40, '5', NULL, NULL, '2025-12-18 18:06:06'),
(29, 3, 41, '5', NULL, NULL, '2025-12-18 18:06:06'),
(30, 3, 42, '5', NULL, NULL, '2025-12-18 18:06:06'),
(31, 3, 43, '5', NULL, NULL, '2025-12-18 18:06:06'),
(32, 3, 44, '5', NULL, NULL, '2025-12-18 18:06:06'),
(33, 3, 45, '5', NULL, NULL, '2025-12-18 18:06:06'),
(34, 3, 46, '5', NULL, NULL, '2025-12-18 18:06:06'),
(35, 3, 47, '5', NULL, NULL, '2025-12-18 18:06:06'),
(36, 3, 48, '5', NULL, NULL, '2025-12-18 18:06:06'),
(37, 4, 37, '1', NULL, NULL, '2025-12-18 18:07:40'),
(38, 4, 38, '1', NULL, NULL, '2025-12-18 18:07:40'),
(39, 4, 39, '1', NULL, NULL, '2025-12-18 18:07:40'),
(40, 4, 40, '1', NULL, NULL, '2025-12-18 18:07:40'),
(41, 4, 41, '1', NULL, NULL, '2025-12-18 18:07:40'),
(42, 4, 42, '1', NULL, NULL, '2025-12-18 18:07:40'),
(43, 4, 43, '1', NULL, NULL, '2025-12-18 18:07:40'),
(44, 4, 44, '1', NULL, NULL, '2025-12-18 18:07:40'),
(45, 4, 45, '1', NULL, NULL, '2025-12-18 18:07:40'),
(46, 4, 46, '1', NULL, NULL, '2025-12-18 18:07:40'),
(47, 4, 47, '1', NULL, NULL, '2025-12-18 18:07:40'),
(48, 4, 48, '1', NULL, NULL, '2025-12-18 18:07:40'),
(49, 5, 25, '3', NULL, NULL, '2025-12-18 18:09:12'),
(50, 5, 26, '3', NULL, NULL, '2025-12-18 18:09:12'),
(51, 5, 27, '3', NULL, NULL, '2025-12-18 18:09:12'),
(52, 5, 28, '3', NULL, NULL, '2025-12-18 18:09:12'),
(53, 5, 29, '3', NULL, NULL, '2025-12-18 18:09:12'),
(54, 5, 30, '3', NULL, NULL, '2025-12-18 18:09:12'),
(55, 5, 31, '3', NULL, NULL, '2025-12-18 18:09:12'),
(56, 5, 32, '3', NULL, NULL, '2025-12-18 18:09:12'),
(57, 5, 33, '3', NULL, NULL, '2025-12-18 18:09:12'),
(58, 5, 34, '3', NULL, NULL, '2025-12-18 18:09:12'),
(59, 5, 35, '3', NULL, NULL, '2025-12-18 18:09:12'),
(60, 5, 36, '3', NULL, NULL, '2025-12-18 18:09:12'),
(61, 6, 25, '3', NULL, NULL, '2025-12-18 18:21:05'),
(62, 6, 26, '3', NULL, NULL, '2025-12-18 18:21:05'),
(63, 6, 27, '3', NULL, NULL, '2025-12-18 18:21:05'),
(64, 6, 28, '4', NULL, NULL, '2025-12-18 18:21:05'),
(65, 6, 29, '2', NULL, NULL, '2025-12-18 18:21:05'),
(66, 6, 30, '4', NULL, NULL, '2025-12-18 18:21:05'),
(67, 6, 31, '5', NULL, NULL, '2025-12-18 18:21:05'),
(68, 6, 32, '2', NULL, NULL, '2025-12-18 18:21:05'),
(69, 6, 33, '2', NULL, NULL, '2025-12-18 18:21:05'),
(70, 6, 34, '3', NULL, NULL, '2025-12-18 18:21:05'),
(71, 6, 35, '3', NULL, NULL, '2025-12-18 18:21:05'),
(72, 6, 36, '4', NULL, NULL, '2025-12-18 18:21:05'),
(73, 7, 37, '5', NULL, NULL, '2025-12-18 18:30:49'),
(74, 7, 38, '5', NULL, NULL, '2025-12-18 18:30:49'),
(75, 7, 39, '5', NULL, NULL, '2025-12-18 18:30:49'),
(76, 7, 40, '5', NULL, NULL, '2025-12-18 18:30:49'),
(77, 7, 41, '5', NULL, NULL, '2025-12-18 18:30:49'),
(78, 7, 42, '5', NULL, NULL, '2025-12-18 18:30:49'),
(79, 7, 43, '5', NULL, NULL, '2025-12-18 18:30:49'),
(80, 7, 44, '5', NULL, NULL, '2025-12-18 18:30:49'),
(81, 7, 45, '5', NULL, NULL, '2025-12-18 18:30:49'),
(82, 7, 46, '5', NULL, NULL, '2025-12-18 18:30:49'),
(83, 7, 47, '5', NULL, NULL, '2025-12-18 18:30:49'),
(84, 7, 48, '5', NULL, NULL, '2025-12-18 18:30:49'),
(85, 8, 37, '5', NULL, NULL, '2025-12-18 18:31:04'),
(86, 8, 38, '5', NULL, NULL, '2025-12-18 18:31:04'),
(87, 8, 39, '5', NULL, NULL, '2025-12-18 18:31:04'),
(88, 8, 40, '4', NULL, NULL, '2025-12-18 18:31:04'),
(89, 8, 41, '4', NULL, NULL, '2025-12-18 18:31:04'),
(90, 8, 42, '4', NULL, NULL, '2025-12-18 18:31:04'),
(91, 8, 43, '4', NULL, NULL, '2025-12-18 18:31:04'),
(92, 8, 44, '4', NULL, NULL, '2025-12-18 18:31:04'),
(93, 8, 45, '4', NULL, NULL, '2025-12-18 18:31:04'),
(94, 8, 46, '4', NULL, NULL, '2025-12-18 18:31:04'),
(95, 8, 47, '5', NULL, NULL, '2025-12-18 18:31:04'),
(96, 8, 48, '5', NULL, NULL, '2025-12-18 18:31:04'),
(97, 9, 13, '5', NULL, NULL, '2025-12-18 18:31:42'),
(98, 9, 14, '5', NULL, NULL, '2025-12-18 18:31:42'),
(99, 9, 15, '5', NULL, NULL, '2025-12-18 18:31:42'),
(100, 9, 16, '5', NULL, NULL, '2025-12-18 18:31:42'),
(101, 9, 17, '5', NULL, NULL, '2025-12-18 18:31:42'),
(102, 9, 18, '5', NULL, NULL, '2025-12-18 18:31:42'),
(103, 9, 19, '5', NULL, NULL, '2025-12-18 18:31:42'),
(104, 9, 20, '5', NULL, NULL, '2025-12-18 18:31:42'),
(105, 9, 21, '5', NULL, NULL, '2025-12-18 18:31:42'),
(106, 9, 22, '5', NULL, NULL, '2025-12-18 18:31:42'),
(107, 9, 23, '5', NULL, NULL, '2025-12-18 18:31:42'),
(108, 9, 24, '5', NULL, NULL, '2025-12-18 18:31:42'),
(109, 10, 49, '5', NULL, NULL, '2025-12-18 18:33:22'),
(110, 10, 50, '5', NULL, NULL, '2025-12-18 18:33:22'),
(111, 10, 51, '5', NULL, NULL, '2025-12-18 18:33:22'),
(112, 10, 52, '5', NULL, NULL, '2025-12-18 18:33:22'),
(113, 10, 53, '5', NULL, NULL, '2025-12-18 18:33:22'),
(114, 10, 54, '5', NULL, NULL, '2025-12-18 18:33:22'),
(115, 10, 55, '5', NULL, NULL, '2025-12-18 18:33:22'),
(116, 10, 56, '5', NULL, NULL, '2025-12-18 18:33:22'),
(117, 10, 57, '5', NULL, NULL, '2025-12-18 18:33:22'),
(118, 10, 58, '5', NULL, NULL, '2025-12-18 18:33:22'),
(119, 10, 59, '5', NULL, NULL, '2025-12-18 18:33:22'),
(120, 10, 60, '5', NULL, NULL, '2025-12-18 18:33:22'),
(121, 11, 13, '5', NULL, NULL, '2025-12-18 18:33:57'),
(122, 11, 14, '5', NULL, NULL, '2025-12-18 18:33:57'),
(123, 11, 15, '5', NULL, NULL, '2025-12-18 18:33:57'),
(124, 11, 16, '5', NULL, NULL, '2025-12-18 18:33:57'),
(125, 11, 17, '4', NULL, NULL, '2025-12-18 18:33:57'),
(126, 11, 18, '4', NULL, NULL, '2025-12-18 18:33:57'),
(127, 11, 19, '4', NULL, NULL, '2025-12-18 18:33:57'),
(128, 11, 20, '4', NULL, NULL, '2025-12-18 18:33:57'),
(129, 11, 21, '4', NULL, NULL, '2025-12-18 18:33:57'),
(130, 11, 22, '4', NULL, NULL, '2025-12-18 18:33:57'),
(131, 11, 23, '4', NULL, NULL, '2025-12-18 18:33:57'),
(132, 11, 24, '5', NULL, NULL, '2025-12-18 18:33:57'),
(133, 12, 49, '3', NULL, NULL, '2025-12-18 18:34:20'),
(134, 12, 50, '4', NULL, NULL, '2025-12-18 18:34:20'),
(135, 12, 51, '4', NULL, NULL, '2025-12-18 18:34:20'),
(136, 12, 52, '2', NULL, NULL, '2025-12-18 18:34:20'),
(137, 12, 53, '3', NULL, NULL, '2025-12-18 18:34:20'),
(138, 12, 54, '4', NULL, NULL, '2025-12-18 18:34:20'),
(139, 12, 55, '3', NULL, NULL, '2025-12-18 18:34:20'),
(140, 12, 56, '4', NULL, NULL, '2025-12-18 18:34:20'),
(141, 12, 57, '4', NULL, NULL, '2025-12-18 18:34:20'),
(142, 12, 58, '3', NULL, NULL, '2025-12-18 18:34:20'),
(143, 12, 59, '3', NULL, NULL, '2025-12-18 18:34:20'),
(144, 12, 60, '5', NULL, NULL, '2025-12-18 18:34:20');

-- --------------------------------------------------------

--
-- Table structure for table `feedback_sessions`
--

CREATE TABLE `feedback_sessions` (
  `id` int(11) NOT NULL,
  `form_id` int(11) NOT NULL,
  `giver_id` int(11) NOT NULL COMMENT 'User yang memberikan feedback',
  `receiver_id` int(11) NOT NULL COMMENT 'User yang menerima feedback',
  `batch_id` int(11) DEFAULT NULL,
  `status` enum('pending','submitted','reviewed') NOT NULL DEFAULT 'pending',
  `submitted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `feedback_sessions`
--

INSERT INTO `feedback_sessions` (`id`, `form_id`, `giver_id`, `receiver_id`, `batch_id`, `status`, `submitted_at`, `created_at`) VALUES
(3, 4, 7, 6, NULL, 'submitted', '2025-12-18 18:06:06', '2025-12-18 18:06:06'),
(4, 4, 7, 5, NULL, 'submitted', '2025-12-18 18:07:40', '2025-12-18 18:07:40'),
(5, 3, 7, 8, NULL, 'submitted', '2025-12-18 18:09:12', '2025-12-18 18:09:12'),
(6, 3, 8, 7, NULL, 'submitted', '2025-12-18 18:21:05', '2025-12-18 18:21:05'),
(7, 4, 8, 6, NULL, 'submitted', '2025-12-18 18:30:49', '2025-12-18 18:30:49'),
(8, 4, 8, 5, NULL, 'submitted', '2025-12-18 18:31:04', '2025-12-18 18:31:04'),
(9, 2, 6, 5, NULL, 'submitted', '2025-12-18 18:31:42', '2025-12-18 18:31:42'),
(10, 5, 5, 8, NULL, 'submitted', '2025-12-18 18:33:22', '2025-12-18 18:33:22'),
(11, 2, 5, 6, NULL, 'submitted', '2025-12-18 18:33:57', '2025-12-18 18:33:57'),
(12, 5, 5, 7, NULL, 'submitted', '2025-12-18 18:34:20', '2025-12-18 18:34:20');

-- --------------------------------------------------------

--
-- Table structure for table `forms`
--

CREATE TABLE `forms` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `type` enum('mentor_to_mentor','mentor_to_management','management_to_mentor','management_to_management') NOT NULL,
  `status` enum('draft','published','archived') NOT NULL DEFAULT 'draft',
  `created_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `forms`
--

INSERT INTO `forms` (`id`, `title`, `description`, `type`, `status`, `created_by`, `created_at`, `updated_at`) VALUES
(1, 'Mentor to Mentor Feedback Form', 'Berikan penilaian jujur untuk rekan mentor Anda dalam 4 kategori: Communication, Teamwork, Responsibility, dan Initiative.', 'mentor_to_mentor', 'published', 1, '2025-12-18 17:12:48', '2025-12-18 17:12:48'),
(2, 'Mentor to Mentor Feedback Form', 'Berikan penilaian jujur untuk rekan mentor Anda dalam 4 kategori: Communication, Teamwork, Responsibility, dan Initiative.', 'mentor_to_mentor', 'published', 1, '2025-12-18 18:04:37', '2025-12-18 18:04:37'),
(3, 'Management to Management Feedback Form', 'Berikan penilaian jujur untuk rekan management Anda dalam 4 kategori: Communication, Teamwork, Responsibility, dan Initiative.', 'management_to_management', 'published', 1, '2025-12-18 18:04:41', '2025-12-18 18:04:41'),
(4, 'Management to Mentor Feedback Form', 'Berikan penilaian untuk mentor dalam 4 kategori utama.', 'management_to_mentor', 'published', 1, '2025-12-18 18:04:45', '2025-12-18 18:04:45'),
(5, 'Mentor to Management Feedback Form', 'Berikan penilaian untuk tim management dalam 4 kategori utama.', 'mentor_to_management', 'published', 1, '2025-12-18 18:04:48', '2025-12-18 18:04:48');

-- --------------------------------------------------------

--
-- Table structure for table `questions`
--

CREATE TABLE `questions` (
  `id` int(11) NOT NULL,
  `form_id` int(11) NOT NULL,
  `text` text NOT NULL,
  `type` enum('multiple_choice','text','rating','checkbox') NOT NULL DEFAULT 'multiple_choice',
  `is_required` tinyint(1) NOT NULL DEFAULT 0,
  `category` varchar(50) DEFAULT NULL,
  `order` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `questions`
--

INSERT INTO `questions` (`id`, `form_id`, `text`, `type`, `is_required`, `category`, `order`, `created_at`) VALUES
(1, 1, 'Bagaimana kemampuan komunikasi verbal dalam menyampaikan ide?', 'rating', 1, NULL, 0, '2025-12-18 17:12:48'),
(2, 1, 'Seberapa baik dalam mendengarkan dan memahami pendapat orang lain?', 'rating', 1, NULL, 1, '2025-12-18 17:12:48'),
(3, 1, 'Bagaimana cara penyampaian feedback yang konstruktif?', 'rating', 1, NULL, 2, '2025-12-18 17:12:48'),
(4, 1, 'Seberapa baik dalam berkolaborasi dengan tim?', 'rating', 1, NULL, 3, '2025-12-18 17:12:48'),
(5, 1, 'Bagaimana kontribusi dalam diskusi kelompok?', 'rating', 1, NULL, 4, '2025-12-18 17:12:48'),
(6, 1, 'Seberapa baik dalam membantu rekan yang kesulitan?', 'rating', 1, NULL, 5, '2025-12-18 17:12:48'),
(7, 1, 'Seberapa konsisten dalam menyelesaikan tugas tepat waktu?', 'rating', 1, NULL, 6, '2025-12-18 17:12:48'),
(8, 1, 'Bagaimana tingkat komitmen terhadap pekerjaan?', 'rating', 1, NULL, 7, '2025-12-18 17:12:48'),
(9, 1, 'Seberapa baik dalam mengambil tanggung jawab atas kesalahan?', 'rating', 1, NULL, 8, '2025-12-18 17:12:48'),
(10, 1, 'Seberapa proaktif dalam mengambil inisiatif?', 'rating', 1, NULL, 9, '2025-12-18 17:12:48'),
(11, 1, 'Bagaimana kemampuan dalam memberikan solusi kreatif?', 'rating', 1, NULL, 10, '2025-12-18 17:12:48'),
(12, 1, 'Seberapa baik dalam mengidentifikasi peluang perbaikan?', 'rating', 1, NULL, 11, '2025-12-18 17:12:48'),
(13, 2, 'Bagaimana kemampuan komunikasi verbal dalam menyampaikan ide?', 'rating', 1, NULL, 0, '2025-12-18 18:04:37'),
(14, 2, 'Seberapa baik dalam mendengarkan dan memahami pendapat orang lain?', 'rating', 1, NULL, 1, '2025-12-18 18:04:37'),
(15, 2, 'Bagaimana cara penyampaian feedback yang konstruktif?', 'rating', 1, NULL, 2, '2025-12-18 18:04:37'),
(16, 2, 'Seberapa baik dalam berkolaborasi dengan tim?', 'rating', 1, NULL, 3, '2025-12-18 18:04:37'),
(17, 2, 'Bagaimana kontribusi dalam diskusi kelompok?', 'rating', 1, NULL, 4, '2025-12-18 18:04:37'),
(18, 2, 'Seberapa baik dalam membantu rekan yang kesulitan?', 'rating', 1, NULL, 5, '2025-12-18 18:04:37'),
(19, 2, 'Seberapa konsisten dalam menyelesaikan tugas tepat waktu?', 'rating', 1, NULL, 6, '2025-12-18 18:04:37'),
(20, 2, 'Bagaimana tingkat komitmen terhadap pekerjaan?', 'rating', 1, NULL, 7, '2025-12-18 18:04:37'),
(21, 2, 'Seberapa baik dalam mengambil tanggung jawab atas kesalahan?', 'rating', 1, NULL, 8, '2025-12-18 18:04:37'),
(22, 2, 'Seberapa proaktif dalam mengambil inisiatif?', 'rating', 1, NULL, 9, '2025-12-18 18:04:37'),
(23, 2, 'Bagaimana kemampuan dalam memberikan solusi kreatif?', 'rating', 1, NULL, 10, '2025-12-18 18:04:37'),
(24, 2, 'Seberapa baik dalam mengidentifikasi peluang perbaikan?', 'rating', 1, NULL, 11, '2025-12-18 18:04:37'),
(25, 3, 'Bagaimana kemampuan komunikasi verbal dalam menyampaikan ide?', 'rating', 1, NULL, 0, '2025-12-18 18:04:41'),
(26, 3, 'Seberapa baik dalam mendengarkan dan memahami pendapat orang lain?', 'rating', 1, NULL, 1, '2025-12-18 18:04:41'),
(27, 3, 'Bagaimana cara penyampaian feedback yang konstruktif?', 'rating', 1, NULL, 2, '2025-12-18 18:04:41'),
(28, 3, 'Seberapa baik dalam berkolaborasi dengan tim?', 'rating', 1, NULL, 3, '2025-12-18 18:04:41'),
(29, 3, 'Bagaimana kontribusi dalam diskusi kelompok?', 'rating', 1, NULL, 4, '2025-12-18 18:04:41'),
(30, 3, 'Seberapa baik dalam membantu rekan yang kesulitan?', 'rating', 1, NULL, 5, '2025-12-18 18:04:41'),
(31, 3, 'Seberapa konsisten dalam menyelesaikan tugas tepat waktu?', 'rating', 1, NULL, 6, '2025-12-18 18:04:41'),
(32, 3, 'Bagaimana tingkat komitmen terhadap pekerjaan?', 'rating', 1, NULL, 7, '2025-12-18 18:04:41'),
(33, 3, 'Seberapa baik dalam mengambil tanggung jawab atas kesalahan?', 'rating', 1, NULL, 8, '2025-12-18 18:04:41'),
(34, 3, 'Seberapa proaktif dalam mengambil inisiatif?', 'rating', 1, NULL, 9, '2025-12-18 18:04:41'),
(35, 3, 'Bagaimana kemampuan dalam memberikan solusi kreatif?', 'rating', 1, NULL, 10, '2025-12-18 18:04:41'),
(36, 3, 'Seberapa baik dalam mengidentifikasi peluang perbaikan?', 'rating', 1, NULL, 11, '2025-12-18 18:04:41'),
(37, 4, 'Bagaimana kemampuan komunikasi verbal dalam menyampaikan ide?', 'rating', 1, NULL, 0, '2025-12-18 18:04:45'),
(38, 4, 'Seberapa baik dalam mendengarkan dan memahami pendapat orang lain?', 'rating', 1, NULL, 1, '2025-12-18 18:04:45'),
(39, 4, 'Bagaimana cara penyampaian feedback yang konstruktif?', 'rating', 1, NULL, 2, '2025-12-18 18:04:45'),
(40, 4, 'Seberapa baik dalam berkolaborasi dengan tim?', 'rating', 1, NULL, 3, '2025-12-18 18:04:45'),
(41, 4, 'Bagaimana kontribusi dalam diskusi kelompok?', 'rating', 1, NULL, 4, '2025-12-18 18:04:45'),
(42, 4, 'Seberapa baik dalam membantu rekan yang kesulitan?', 'rating', 1, NULL, 5, '2025-12-18 18:04:45'),
(43, 4, 'Seberapa konsisten dalam menyelesaikan tugas tepat waktu?', 'rating', 1, NULL, 6, '2025-12-18 18:04:45'),
(44, 4, 'Bagaimana tingkat komitmen terhadap pekerjaan?', 'rating', 1, NULL, 7, '2025-12-18 18:04:45'),
(45, 4, 'Seberapa baik dalam mengambil tanggung jawab atas kesalahan?', 'rating', 1, NULL, 8, '2025-12-18 18:04:45'),
(46, 4, 'Seberapa proaktif dalam mengambil inisiatif?', 'rating', 1, NULL, 9, '2025-12-18 18:04:45'),
(47, 4, 'Bagaimana kemampuan dalam memberikan solusi kreatif?', 'rating', 1, NULL, 10, '2025-12-18 18:04:45'),
(48, 4, 'Seberapa baik dalam mengidentifikasi peluang perbaikan?', 'rating', 1, NULL, 11, '2025-12-18 18:04:45'),
(49, 5, 'Bagaimana kemampuan komunikasi verbal dalam menyampaikan ide?', 'rating', 1, NULL, 0, '2025-12-18 18:04:48'),
(50, 5, 'Seberapa baik dalam mendengarkan dan memahami pendapat orang lain?', 'rating', 1, NULL, 1, '2025-12-18 18:04:48'),
(51, 5, 'Bagaimana cara penyampaian feedback yang konstruktif?', 'rating', 1, NULL, 2, '2025-12-18 18:04:48'),
(52, 5, 'Seberapa baik dalam berkolaborasi dengan tim?', 'rating', 1, NULL, 3, '2025-12-18 18:04:48'),
(53, 5, 'Bagaimana kontribusi dalam diskusi kelompok?', 'rating', 1, NULL, 4, '2025-12-18 18:04:48'),
(54, 5, 'Seberapa baik dalam membantu rekan yang kesulitan?', 'rating', 1, NULL, 5, '2025-12-18 18:04:48'),
(55, 5, 'Seberapa konsisten dalam menyelesaikan tugas tepat waktu?', 'rating', 1, NULL, 6, '2025-12-18 18:04:48'),
(56, 5, 'Bagaimana tingkat komitmen terhadap pekerjaan?', 'rating', 1, NULL, 7, '2025-12-18 18:04:48'),
(57, 5, 'Seberapa baik dalam mengambil tanggung jawab atas kesalahan?', 'rating', 1, NULL, 8, '2025-12-18 18:04:48'),
(58, 5, 'Seberapa proaktif dalam mengambil inisiatif?', 'rating', 1, NULL, 9, '2025-12-18 18:04:48'),
(59, 5, 'Bagaimana kemampuan dalam memberikan solusi kreatif?', 'rating', 1, NULL, 10, '2025-12-18 18:04:48'),
(60, 5, 'Seberapa baik dalam mengidentifikasi peluang perbaikan?', 'rating', 1, NULL, 11, '2025-12-18 18:04:48');

-- --------------------------------------------------------

--
-- Table structure for table `question_options`
--

CREATE TABLE `question_options` (
  `id` int(11) NOT NULL,
  `question_id` int(11) NOT NULL,
  `text` varchar(255) NOT NULL,
  `order` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `question_options`
--

INSERT INTO `question_options` (`id`, `question_id`, `text`, `order`) VALUES
(1, 1, '1', 0),
(2, 1, '2', 1),
(3, 1, '3', 2),
(4, 1, '4', 3),
(5, 1, '5', 4),
(6, 2, '1', 0),
(7, 2, '2', 1),
(8, 2, '3', 2),
(9, 2, '4', 3),
(10, 2, '5', 4),
(11, 3, '1', 0),
(12, 3, '2', 1),
(13, 3, '3', 2),
(14, 3, '4', 3),
(15, 3, '5', 4),
(16, 4, '1', 0),
(17, 4, '2', 1),
(18, 4, '3', 2),
(19, 4, '4', 3),
(20, 4, '5', 4),
(21, 5, '1', 0),
(22, 5, '2', 1),
(23, 5, '3', 2),
(24, 5, '4', 3),
(25, 5, '5', 4),
(26, 6, '1', 0),
(27, 6, '2', 1),
(28, 6, '3', 2),
(29, 6, '4', 3),
(30, 6, '5', 4),
(31, 7, '1', 0),
(32, 7, '2', 1),
(33, 7, '3', 2),
(34, 7, '4', 3),
(35, 7, '5', 4),
(36, 8, '1', 0),
(37, 8, '2', 1),
(38, 8, '3', 2),
(39, 8, '4', 3),
(40, 8, '5', 4),
(41, 9, '1', 0),
(42, 9, '2', 1),
(43, 9, '3', 2),
(44, 9, '4', 3),
(45, 9, '5', 4),
(46, 10, '1', 0),
(47, 10, '2', 1),
(48, 10, '3', 2),
(49, 10, '4', 3),
(50, 10, '5', 4),
(51, 11, '1', 0),
(52, 11, '2', 1),
(53, 11, '3', 2),
(54, 11, '4', 3),
(55, 11, '5', 4),
(56, 12, '1', 0),
(57, 12, '2', 1),
(58, 12, '3', 2),
(59, 12, '4', 3),
(60, 12, '5', 4),
(61, 13, '1', 0),
(62, 13, '2', 1),
(63, 13, '3', 2),
(64, 13, '4', 3),
(65, 13, '5', 4),
(66, 14, '1', 0),
(67, 14, '2', 1),
(68, 14, '3', 2),
(69, 14, '4', 3),
(70, 14, '5', 4),
(71, 15, '1', 0),
(72, 15, '2', 1),
(73, 15, '3', 2),
(74, 15, '4', 3),
(75, 15, '5', 4),
(76, 16, '1', 0),
(77, 16, '2', 1),
(78, 16, '3', 2),
(79, 16, '4', 3),
(80, 16, '5', 4),
(81, 17, '1', 0),
(82, 17, '2', 1),
(83, 17, '3', 2),
(84, 17, '4', 3),
(85, 17, '5', 4),
(86, 18, '1', 0),
(87, 18, '2', 1),
(88, 18, '3', 2),
(89, 18, '4', 3),
(90, 18, '5', 4),
(91, 19, '1', 0),
(92, 19, '2', 1),
(93, 19, '3', 2),
(94, 19, '4', 3),
(95, 19, '5', 4),
(96, 20, '1', 0),
(97, 20, '2', 1),
(98, 20, '3', 2),
(99, 20, '4', 3),
(100, 20, '5', 4),
(101, 21, '1', 0),
(102, 21, '2', 1),
(103, 21, '3', 2),
(104, 21, '4', 3),
(105, 21, '5', 4),
(106, 22, '1', 0),
(107, 22, '2', 1),
(108, 22, '3', 2),
(109, 22, '4', 3),
(110, 22, '5', 4),
(111, 23, '1', 0),
(112, 23, '2', 1),
(113, 23, '3', 2),
(114, 23, '4', 3),
(115, 23, '5', 4),
(116, 24, '1', 0),
(117, 24, '2', 1),
(118, 24, '3', 2),
(119, 24, '4', 3),
(120, 24, '5', 4),
(121, 25, '1', 0),
(122, 25, '2', 1),
(123, 25, '3', 2),
(124, 25, '4', 3),
(125, 25, '5', 4),
(126, 26, '1', 0),
(127, 26, '2', 1),
(128, 26, '3', 2),
(129, 26, '4', 3),
(130, 26, '5', 4),
(131, 27, '1', 0),
(132, 27, '2', 1),
(133, 27, '3', 2),
(134, 27, '4', 3),
(135, 27, '5', 4),
(136, 28, '1', 0),
(137, 28, '2', 1),
(138, 28, '3', 2),
(139, 28, '4', 3),
(140, 28, '5', 4),
(141, 29, '1', 0),
(142, 29, '2', 1),
(143, 29, '3', 2),
(144, 29, '4', 3),
(145, 29, '5', 4),
(146, 30, '1', 0),
(147, 30, '2', 1),
(148, 30, '3', 2),
(149, 30, '4', 3),
(150, 30, '5', 4),
(151, 31, '1', 0),
(152, 31, '2', 1),
(153, 31, '3', 2),
(154, 31, '4', 3),
(155, 31, '5', 4),
(156, 32, '1', 0),
(157, 32, '2', 1),
(158, 32, '3', 2),
(159, 32, '4', 3),
(160, 32, '5', 4),
(161, 33, '1', 0),
(162, 33, '2', 1),
(163, 33, '3', 2),
(164, 33, '4', 3),
(165, 33, '5', 4),
(166, 34, '1', 0),
(167, 34, '2', 1),
(168, 34, '3', 2),
(169, 34, '4', 3),
(170, 34, '5', 4),
(171, 35, '1', 0),
(172, 35, '2', 1),
(173, 35, '3', 2),
(174, 35, '4', 3),
(175, 35, '5', 4),
(176, 36, '1', 0),
(177, 36, '2', 1),
(178, 36, '3', 2),
(179, 36, '4', 3),
(180, 36, '5', 4),
(181, 37, '1', 0),
(182, 37, '2', 1),
(183, 37, '3', 2),
(184, 37, '4', 3),
(185, 37, '5', 4),
(186, 38, '1', 0),
(187, 38, '2', 1),
(188, 38, '3', 2),
(189, 38, '4', 3),
(190, 38, '5', 4),
(191, 39, '1', 0),
(192, 39, '2', 1),
(193, 39, '3', 2),
(194, 39, '4', 3),
(195, 39, '5', 4),
(196, 40, '1', 0),
(197, 40, '2', 1),
(198, 40, '3', 2),
(199, 40, '4', 3),
(200, 40, '5', 4),
(201, 41, '1', 0),
(202, 41, '2', 1),
(203, 41, '3', 2),
(204, 41, '4', 3),
(205, 41, '5', 4),
(206, 42, '1', 0),
(207, 42, '2', 1),
(208, 42, '3', 2),
(209, 42, '4', 3),
(210, 42, '5', 4),
(211, 43, '1', 0),
(212, 43, '2', 1),
(213, 43, '3', 2),
(214, 43, '4', 3),
(215, 43, '5', 4),
(216, 44, '1', 0),
(217, 44, '2', 1),
(218, 44, '3', 2),
(219, 44, '4', 3),
(220, 44, '5', 4),
(221, 45, '1', 0),
(222, 45, '2', 1),
(223, 45, '3', 2),
(224, 45, '4', 3),
(225, 45, '5', 4),
(226, 46, '1', 0),
(227, 46, '2', 1),
(228, 46, '3', 2),
(229, 46, '4', 3),
(230, 46, '5', 4),
(231, 47, '1', 0),
(232, 47, '2', 1),
(233, 47, '3', 2),
(234, 47, '4', 3),
(235, 47, '5', 4),
(236, 48, '1', 0),
(237, 48, '2', 1),
(238, 48, '3', 2),
(239, 48, '4', 3),
(240, 48, '5', 4),
(241, 49, '1', 0),
(242, 49, '2', 1),
(243, 49, '3', 2),
(244, 49, '4', 3),
(245, 49, '5', 4),
(246, 50, '1', 0),
(247, 50, '2', 1),
(248, 50, '3', 2),
(249, 50, '4', 3),
(250, 50, '5', 4),
(251, 51, '1', 0),
(252, 51, '2', 1),
(253, 51, '3', 2),
(254, 51, '4', 3),
(255, 51, '5', 4),
(256, 52, '1', 0),
(257, 52, '2', 1),
(258, 52, '3', 2),
(259, 52, '4', 3),
(260, 52, '5', 4),
(261, 53, '1', 0),
(262, 53, '2', 1),
(263, 53, '3', 2),
(264, 53, '4', 3),
(265, 53, '5', 4),
(266, 54, '1', 0),
(267, 54, '2', 1),
(268, 54, '3', 2),
(269, 54, '4', 3),
(270, 54, '5', 4),
(271, 55, '1', 0),
(272, 55, '2', 1),
(273, 55, '3', 2),
(274, 55, '4', 3),
(275, 55, '5', 4),
(276, 56, '1', 0),
(277, 56, '2', 1),
(278, 56, '3', 2),
(279, 56, '4', 3),
(280, 56, '5', 4),
(281, 57, '1', 0),
(282, 57, '2', 1),
(283, 57, '3', 2),
(284, 57, '4', 3),
(285, 57, '5', 4),
(286, 58, '1', 0),
(287, 58, '2', 1),
(288, 58, '3', 2),
(289, 58, '4', 3),
(290, 58, '5', 4),
(291, 59, '1', 0),
(292, 59, '2', 1),
(293, 59, '3', 2),
(294, 59, '4', 3),
(295, 59, '5', 4),
(296, 60, '1', 0),
(297, 60, '2', 1),
(298, 60, '3', 2),
(299, 60, '4', 3),
(300, 60, '5', 4);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `name` varchar(100) NOT NULL,
  `role` enum('admin','mentor','manajemen') NOT NULL DEFAULT 'mentor',
  `division` varchar(100) DEFAULT NULL,
  `position` varchar(100) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `avatar_url` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `email`, `password`, `name`, `role`, `division`, `position`, `status`, `avatar_url`, `created_at`, `updated_at`) VALUES
(1, 'admin', 'admin@ilinsight.com', '$2b$10$JiezXuQ.tBw.3PZOS9w/JeBTw7oTGWjTo3z8Lfseu2GQO4yWhTDuO', 'Super Admin', 'admin', 'IT', 'System Administrator', 'active', NULL, '2025-12-18 15:41:01', '2025-12-18 15:51:37'),
(5, 'mentor1', 'mentor1@gmail.com', '$2b$10$3xW5ZlnPo9/vsUbZzN6o3eHkmcroaXOBLUY7LpyWXXxLIv5sHI3le', 'Mentor Satu', 'mentor', 'Tech Mobile', 'Senior', 'active', NULL, '2025-12-18 17:51:28', '2025-12-18 17:51:28'),
(6, 'mentor2', 'mentor2@gmail.com', '$2b$10$aBMuyccNT2BZ18A1jFNHQOiw7lrr7U6rUU29qxBJ5Z3vhZMaIC0te', 'Mentor Dua', 'mentor', 'Tech Mobile', 'Senior', 'active', NULL, '2025-12-18 17:52:14', '2025-12-18 17:52:14'),
(7, 'manajemen1', 'manajemen1@gmail.com', '$2b$10$t9gH16ifxx2/1d9PlbZuYe5m92p2UZMri0M12imotFx8QiRPMPm6O', 'Manajemen Satu', 'manajemen', 'Prodev', 'Senior', 'active', NULL, '2025-12-18 17:53:04', '2025-12-18 17:53:04'),
(8, 'manajemen2', 'manajemen2@gmail.com', '$2b$10$pZBpOE/dOn2lH9u/c4w3oeSmCQSAkWzjJXJI32XBKmDAxoTpZpL3q', 'Manajemen Dua', 'manajemen', 'Sosmed', 'Gak tw', 'active', NULL, '2025-12-18 17:53:45', '2025-12-18 17:53:45');

-- --------------------------------------------------------

--
-- Table structure for table `user_batches`
--

CREATE TABLE `user_batches` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `batch_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `user_scores`
--

CREATE TABLE `user_scores` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `batch_id` int(11) DEFAULT NULL,
  `category` varchar(50) NOT NULL COMMENT 'e.g. Communication, Teamwork',
  `score` decimal(3,2) NOT NULL COMMENT 'Skor 0.00 - 5.00',
  `total_feedbacks` int(11) NOT NULL DEFAULT 0,
  `followed_up` tinyint(1) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_scores`
--

INSERT INTO `user_scores` (`id`, `user_id`, `batch_id`, `category`, `score`, `total_feedbacks`, `followed_up`, `updated_at`) VALUES
(3, 8, NULL, 'general', 0.00, 0, 1, '2025-12-18 17:56:00'),
(4, 8, NULL, 'general', 0.00, 0, 0, '2025-12-18 17:56:01'),
(5, 6, NULL, 'general', 0.00, 0, 1, '2025-12-18 17:56:05'),
(6, 5, NULL, 'general', 0.00, 0, 1, '2025-12-18 17:56:06');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `ai_analysis`
--
ALTER TABLE `ai_analysis`
  ADD PRIMARY KEY (`id`),
  ADD KEY `session_id` (`session_id`);

--
-- Indexes for table `batches`
--
ALTER TABLE `batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `feedback_responses`
--
ALTER TABLE `feedback_responses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `session_id` (`session_id`),
  ADD KEY `question_id` (`question_id`),
  ADD KEY `selected_option_id` (`selected_option_id`);

--
-- Indexes for table `feedback_sessions`
--
ALTER TABLE `feedback_sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `form_id` (`form_id`),
  ADD KEY `giver_id` (`giver_id`),
  ADD KEY `receiver_id` (`receiver_id`),
  ADD KEY `batch_id` (`batch_id`);

--
-- Indexes for table `forms`
--
ALTER TABLE `forms`
  ADD PRIMARY KEY (`id`),
  ADD KEY `created_by` (`created_by`);

--
-- Indexes for table `questions`
--
ALTER TABLE `questions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `form_id` (`form_id`);

--
-- Indexes for table `question_options`
--
ALTER TABLE `question_options`
  ADD PRIMARY KEY (`id`),
  ADD KEY `question_id` (`question_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `user_batches`
--
ALTER TABLE `user_batches`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user_batch` (`user_id`,`batch_id`),
  ADD KEY `batch_id` (`batch_id`);

--
-- Indexes for table `user_scores`
--
ALTER TABLE `user_scores`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `batch_id` (`batch_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `ai_analysis`
--
ALTER TABLE `ai_analysis`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `batches`
--
ALTER TABLE `batches`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `feedback_responses`
--
ALTER TABLE `feedback_responses`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=145;

--
-- AUTO_INCREMENT for table `feedback_sessions`
--
ALTER TABLE `feedback_sessions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `forms`
--
ALTER TABLE `forms`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `questions`
--
ALTER TABLE `questions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=61;

--
-- AUTO_INCREMENT for table `question_options`
--
ALTER TABLE `question_options`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=301;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `user_batches`
--
ALTER TABLE `user_batches`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `user_scores`
--
ALTER TABLE `user_scores`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `ai_analysis`
--
ALTER TABLE `ai_analysis`
  ADD CONSTRAINT `ai_analysis_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `feedback_sessions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `feedback_responses`
--
ALTER TABLE `feedback_responses`
  ADD CONSTRAINT `feedback_responses_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `feedback_sessions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `feedback_responses_ibfk_2` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `feedback_responses_ibfk_3` FOREIGN KEY (`selected_option_id`) REFERENCES `question_options` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `feedback_sessions`
--
ALTER TABLE `feedback_sessions`
  ADD CONSTRAINT `feedback_sessions_ibfk_1` FOREIGN KEY (`form_id`) REFERENCES `forms` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `feedback_sessions_ibfk_2` FOREIGN KEY (`giver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `feedback_sessions_ibfk_3` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `feedback_sessions_ibfk_4` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `forms`
--
ALTER TABLE `forms`
  ADD CONSTRAINT `forms_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `questions`
--
ALTER TABLE `questions`
  ADD CONSTRAINT `questions_ibfk_1` FOREIGN KEY (`form_id`) REFERENCES `forms` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `question_options`
--
ALTER TABLE `question_options`
  ADD CONSTRAINT `question_options_ibfk_1` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_batches`
--
ALTER TABLE `user_batches`
  ADD CONSTRAINT `user_batches_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_batches_ibfk_2` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_scores`
--
ALTER TABLE `user_scores`
  ADD CONSTRAINT `user_scores_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_scores_ibfk_2` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
