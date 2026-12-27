-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Jun 18, 2025 at 05:04 PM
-- Server version: 9.1.0
-- PHP Version: 8.3.14

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `enig_giftcard_merchant`
--

-- --------------------------------------------------------

--
-- Table structure for table `category`
--

DROP TABLE IF EXISTS `category`;
CREATE TABLE IF NOT EXISTS `category` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `category`
--

INSERT INTO `category` (`id`, `name`) VALUES
(1, 'Fashion'),
(2, 'Cosmetics'),
(3, 'Electronics'),
(4, 'Toys & Stationary'),
(5, 'Salon'),
(6, 'Sport & Fitness'),
(7, 'Supermarket'),
(8, 'Entertainment');

-- --------------------------------------------------------

--
-- Table structure for table `merchant`
--

DROP TABLE IF EXISTS `merchant`;
CREATE TABLE IF NOT EXISTS `merchant` (
  `id` int NOT NULL AUTO_INCREMENT,
  `brc_number` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `branch` varchar(255) NOT NULL,
  `contact_number` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `logo` varchar(255) DEFAULT NULL,
  `valid_period` int NOT NULL,
  `acc_number` varchar(255) NOT NULL,
  `address_number` varchar(255) NOT NULL,
  `street_name` varchar(255) NOT NULL,
  `city` varchar(255) NOT NULL,
  `district` varchar(255) NOT NULL,
  `province` varchar(255) NOT NULL,
  `country` varchar(255) NOT NULL,
  `status` varchar(255) NOT NULL,
  `acc_type` varchar(255) NOT NULL,
  `bank_name` varchar(255) NOT NULL,
  `bank_branch` varchar(255) NOT NULL,
  `acc_owner` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `IDX_d5359bb1829c44c89f3804a4d3` (`brc_number`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `merchant`
--

INSERT INTO `merchant` (`id`, `brc_number`, `name`, `branch`, `contact_number`, `image`, `logo`, `valid_period`, `acc_number`, `address_number`, `street_name`, `city`, `district`, `province`, `country`, `status`, `acc_type`, `bank_name`, `bank_branch`, `acc_owner`) VALUES
(2, 'SAMPLE-001', 'Cool Planet', 'Colombo', '0110000000', '1749713963490-95853573.webp', '1749713963492-777564918.png', 180, '0000000000', '1', 'Sample Street', 'Maharagama', 'Colombo', 'Western', 'Sri Lanka', 'ACTIVE', '', '', '', '');

-- --------------------------------------------------------

--
-- Table structure for table `merchant_category`
--

DROP TABLE IF EXISTS `merchant_category`;
CREATE TABLE IF NOT EXISTS `merchant_category` (
  `id` int NOT NULL AUTO_INCREMENT,
  `merchant_id` int DEFAULT NULL,
  `category_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK_5bc500480db15a7ecf133d1dd97` (`merchant_id`),
  KEY `FK_71735ae332d8263c02536f01f84` (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `merchant_category`
--

INSERT INTO `merchant_category` (`id`, `merchant_id`, `category_id`) VALUES
(3, 2, 1),
(4, 2, 2);

--
-- Constraints for dumped tables
--

--
-- Constraints for table `merchant_category`
--
ALTER TABLE `merchant_category`
  ADD CONSTRAINT `FK_5bc500480db15a7ecf133d1dd97` FOREIGN KEY (`merchant_id`) REFERENCES `merchant` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `FK_71735ae332d8263c02536f01f84` FOREIGN KEY (`category_id`) REFERENCES `category` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
