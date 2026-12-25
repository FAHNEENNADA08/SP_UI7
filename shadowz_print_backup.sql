/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-11.4.4-MariaDB, for Win64 (AMD64)
--
-- Host: 127.0.0.1    Database: shadowz_print
-- ------------------------------------------------------
-- Server version	11.4.4-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `admin_sessions`
--

DROP TABLE IF EXISTS `admin_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `admin_sessions` (
  `token` varchar(128) NOT NULL,
  `admin_id` int(11) NOT NULL,
  `two_fa_verified` tinyint(1) NOT NULL DEFAULT 0,
  `expires_at` datetime NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`token`),
  KEY `fk_admin_session_admin` (`admin_id`),
  CONSTRAINT `fk_admin_session_admin` FOREIGN KEY (`admin_id`) REFERENCES `admins` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin_sessions`
--

LOCK TABLES `admin_sessions` WRITE;
/*!40000 ALTER TABLE `admin_sessions` DISABLE KEYS */;
INSERT INTO `admin_sessions` VALUES
('_EXRsiVzud5EYFkS2gUviSiTMVpDcPNziFasWvGi79aRPP4J',1,1,'2027-01-01 13:23:11','2026-12-25 18:51:41'),
('ay26_J091IvQnPTYZkhtx9HpgIJPkLIYdmiNtOy_8k3YLEDw',1,1,'2027-01-01 13:16:44','2026-12-25 18:46:44'),
('oTyuurpimSWKXWKvElphRsDDAKfsoubiCd4QqPFn3OGVvr36',1,1,'2027-01-01 13:17:40','2026-12-25 18:47:40');
/*!40000 ALTER TABLE `admin_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `admins`
--

DROP TABLE IF EXISTS `admins`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `admins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(80) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `totp_secret` varchar(64) NOT NULL,
  `totp_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `recovery_codes_json` text NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admins`
--

LOCK TABLES `admins` WRITE;
/*!40000 ALTER TABLE `admins` DISABLE KEYS */;
INSERT INTO `admins` VALUES
(1,'admin','e79ff892526637f153d87ae197a740aa$cdf4bce97c5e72bfecb1b43c2c429716b2c24e89eb78118c7c64dba9388dd5b0','LUQXFEHSKAKZVNI4MIO4ET3E37633TPV',1,'[\"07fc5f94c5fd73baa697e5c0327f125a$1210ba72b8f7a79287ad3d0f1088eb89d513709b779a7ffdf11b84d1197c7fe0\", \"0416a3c45f2cd814d3646b4d4bdda1fa$3135a94f7e77c421a483b95f0220d50c8e770399411a9122761009304b98e15e\", \"aaaf24bfc4b1bc5cb08a5803677c75d9$cd59a51651cc584d9d8b76001eb33c9940c6cf25c3a56f19f9135c8d192d8520\", \"ea850b87c4fe6f4df75286416748ea6b$52d5f0173e57cddd1dc8503a2065bce8e16ecc781d4ce2cd0171a1810e73b6c6\", \"3c24aac84c9121c0d0c11e16eb624342$420ea5d6235ff96844c7db48a7a4dbe568823fc567f688453a9b6e9f620e4b08\", \"aeb21b51ec851cd2baa20ee666f8a987$232b1ac208aa0e853a820e1031b343f986146a040fda3b0ae2a5a75ef2ce1288\", \"d463850f7c3e2419cc48c92876db36d8$00f51b3c104c48992300a8b62145a272ecd444281f715b246679cf3fd6e45a60\", \"55fa282e3173a27da7daabf429068f84$efd839d9fcaaf8de90f6fec2c2397196640ff3b37360934842a9084666457417\"]','2026-12-13 13:50:59','2026-12-25 18:46:49');
/*!40000 ALTER TABLE `admins` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `custom_request_images`
--

DROP TABLE IF EXISTS `custom_request_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `custom_request_images` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `request_id` int(11) NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `original_filename` varchar(255) DEFAULT '',
  `file_size_bytes` int(11) NOT NULL DEFAULT 0,
  `sort_order` int(11) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_cri_request` (`request_id`,`sort_order`),
  CONSTRAINT `fk_cri_request` FOREIGN KEY (`request_id`) REFERENCES `custom_size_requests` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `custom_request_images`
--

LOCK TABLES `custom_request_images` WRITE;
/*!40000 ALTER TABLE `custom_request_images` DISABLE KEYS */;
/*!40000 ALTER TABLE `custom_request_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `custom_size_requests`
--

DROP TABLE IF EXISTS `custom_size_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `custom_size_requests` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `request_no` varchar(40) NOT NULL,
  `product_id` int(11) DEFAULT NULL,
  `is_custom_product` tinyint(1) NOT NULL DEFAULT 0,
  `requested_product_name` varchar(200) NOT NULL DEFAULT '',
  `product_description` text DEFAULT NULL,
  `customer_id` int(11) DEFAULT NULL,
  `customer_name` varchar(140) NOT NULL,
  `customer_email` varchar(160) NOT NULL,
  `customer_phone` varchar(32) NOT NULL,
  `selected_colour` varchar(100) NOT NULL,
  `custom_name_text` varchar(160) DEFAULT '',
  `req_x_mm` decimal(8,2) DEFAULT NULL,
  `req_y_mm` decimal(8,2) DEFAULT NULL,
  `req_z_mm` decimal(8,2) DEFAULT NULL,
  `dimensions_assistance_required` tinyint(1) NOT NULL DEFAULT 0,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `customer_notes` text DEFAULT NULL,
  `quoted_price` decimal(10,2) DEFAULT NULL,
  `status` varchar(40) NOT NULL DEFAULT 'Pending Review',
  `admin_notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `request_no` (`request_no`),
  KEY `fk_csr_product` (`product_id`),
  KEY `fk_csr_customer` (`customer_id`),
  CONSTRAINT `fk_csr_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_csr_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `custom_size_requests`
--

LOCK TABLES `custom_size_requests` WRITE;
/*!40000 ALTER TABLE `custom_size_requests` DISABLE KEYS */;
INSERT INTO `custom_size_requests` VALUES
(2,'CSR-261213-DDD0',2,0,'Birds Wall Decor',NULL,2,'Ayyub Kader Mohideen','ayubmohideen@gmail.com','8108092224','Pearl Ivory White (PLA+)','',160.00,140.00,45.00,0,1,'',500.00,'Request Received','2000','2026-12-13 14:03:16','2026-12-25 18:39:33');
/*!40000 ALTER TABLE `custom_size_requests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_carts`
--

DROP TABLE IF EXISTS `customer_carts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customer_carts` (
  `customer_id` int(11) NOT NULL,
  `items_json` longtext NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`customer_id`),
  CONSTRAINT `fk_cust_cart_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_carts`
--

LOCK TABLES `customer_carts` WRITE;
/*!40000 ALTER TABLE `customer_carts` DISABLE KEYS */;
INSERT INTO `customer_carts` VALUES
(2,'[{\"colour_label\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"filament_id\": 7, \"hex\": \"#2D3748\", \"image\": \"/static/media/products/RDS-BMK-002/img_01.webp\", \"mrp\": 339, \"name\": \"Simons Cat Bookmark\", \"price\": 279, \"qty\": 1, \"sku\": \"RDS-BMK-002\", \"slug\": \"simons-cat-bookmark\"}, {\"sku\": \"HWD-DNP-001\", \"name\": \"Dual Name Print\", \"mrp\": 960, \"price\": 799, \"image\": \"/static/media/products/HWD-DNP-001/img_01.webp\", \"filament_id\": 7, \"colour_label\": \"Carbon Charcoal (PETG)\", \"hex\": \"#2D3748\", \"custom_name_text\": \"\", \"qty\": 1, \"slug\": \"dual-name-print\"}]','2026-12-17 20:49:10'),
(14,'[{\"colour_label\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"filament_id\": 7, \"hex\": \"#2D3748\", \"image\": \"/static/media/products/TPC-IEM-001/img_01.webp\", \"mrp\": 840, \"name\": \"Customized IEM Case\", \"price\": 699, \"qty\": 4, \"sku\": \"TPC-IEM-001\", \"slug\": \"customized-iem-case\"}]','2026-12-15 00:17:18');
/*!40000 ALTER TABLE `customer_carts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_sessions`
--

DROP TABLE IF EXISTS `customer_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customer_sessions` (
  `token` varchar(128) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`token`),
  KEY `fk_cust_sess_customer` (`customer_id`),
  CONSTRAINT `fk_cust_sess_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_sessions`
--

LOCK TABLES `customer_sessions` WRITE;
/*!40000 ALTER TABLE `customer_sessions` DISABLE KEYS */;
INSERT INTO `customer_sessions` VALUES
('rWvFmJvjAYHHaD4QvwE26KVmOA4LnOQAYCXMkp67R9QqlRZL',2,'2027-01-13 18:47:50','2026-12-15 00:17:50');
/*!40000 ALTER TABLE `customer_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(140) NOT NULL,
  `email` varchar(160) DEFAULT NULL,
  `phone` varchar(32) NOT NULL,
  `address` text NOT NULL,
  `city` varchar(100) DEFAULT '',
  `state` varchar(100) DEFAULT '',
  `pincode` varchar(20) DEFAULT '',
  `gst_number` varchar(32) DEFAULT '',
  `email_verified` tinyint(1) NOT NULL DEFAULT 0,
  `phone_verified` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_customers_phone` (`phone`),
  KEY `idx_customers_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=62 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
INSERT INTO `customers` VALUES
(2,'ayub','ayubmohideen@gmail.com','8108092224','Crescent High School Road, Azad Nagar, opp. Royal Palace Hall, Pailipada, Trombay','mumbai','Maharashtra','400088','',1,0,'2026-12-13 14:13:47','2026-12-18 00:07:22'),
(14,'Fatimagowda','fatimagowda@gmail.com','','','','','','',1,0,'2026-12-14 09:20:03','2026-12-14 09:20:03');
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `email_otps`
--

DROP TABLE IF EXISTS `email_otps`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `email_otps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(160) NOT NULL,
  `otp_hash` varchar(255) NOT NULL,
  `expires_at` datetime NOT NULL,
  `verified` tinyint(1) NOT NULL DEFAULT 0,
  `attempts` int(11) NOT NULL DEFAULT 0,
  `verification_token` varchar(128) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_email_otps_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=94 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `email_otps`
--

LOCK TABLES `email_otps` WRITE;
/*!40000 ALTER TABLE `email_otps` DISABLE KEYS */;
INSERT INTO `email_otps` VALUES
(2,'ayubmohideen@gmail.com','67f259e53fa171b2f344e3a0863e5c40$02e068c993c1089550aec7788ddfda7fa56d416913b0575ab594ed6ec887c25f','2026-12-13 08:53:37',1,0,'LevUrZDhLe4UPrz6GeOX0KbOjv-Vuw3loUlezn1kcMQ','2026-12-13 14:13:37'),
(12,'ayubmohideen@gmail.com','ff4f23c172f9e0ac4cf660f1c7787650$0e3d1fe884ff5f019b22783dcaf1e902d57c29779fff2b258aa5658d24f392a2','2026-12-13 10:38:47',0,0,NULL,'2026-12-13 15:58:47'),
(13,'ayubmohideen@gmail.com','d5948efe485979f35b0b723e59fae5b5$2e81c0de0de211a715d4e46758bee3fa9758e4d4a4260dac9af273336411d668','2026-12-13 10:40:29',0,0,NULL,'2026-12-13 16:00:29'),
(17,'ayubmohideen@gmail.com','949ca46c3e465733178c31fa09c3ee95$40b7e7beb0b43cd902ada12472626bf20b0c89f91d7f484c0ba14a85102fb32d','2026-12-14 01:24:52',1,0,'XQXXOvdu65YrgIjdot-ZuuSp0_qj5tQ2Cl8sraga814','2026-12-14 06:44:52'),
(22,'ayubmohideen@gmail.com','633ee600769d8176824bb13ec7a08d72$e54c0a1ce15a92849ce6f27d963251fe60a3005e30b10230aa12f70eee93570a','2026-12-14 02:22:06',0,0,NULL,'2026-12-14 07:42:06'),
(23,'ayubmohideen@gmail.com','c19e3ee986567f9cc439fc65805c4917$d586c6fb3ae607ebf8ff8c4b2de8b2734d99fa2de98167de76ddbce226724691','2026-12-14 02:37:42',1,0,'GHgZFi3xARhodU3IymTKy8SDYMiUmW_v3zw_lgoqekg','2026-12-14 07:57:42'),
(28,'fatimagowda@gmail.com','fcd5b9e4454027c5517d11112a86e02d$7489214ae00d11b33cca808fccb4b9d69349934ef711e2adc23f582bff966996','2026-12-14 03:59:38',1,0,'FH7389O7fsufPufM0g0BmGM_od_cgwyTtGmyyBR5YUA','2026-12-14 09:19:39'),
(34,'ayubmohideen@gmail.com','25c8f516f4d26c7394afe1fc98216625$c7af65e52a5c2815aadac8a77b63a872d6511a3dc56a67878d6a59085eb37460','2026-12-14 18:57:33',1,0,'RiFM9qu3BaaY00MwiWFurC3_I6b8QLuf_JPHFkwy43Q','2026-12-15 00:17:33');
/*!40000 ALTER TABLE `email_otps` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `filament_logs`
--

DROP TABLE IF EXISTS `filament_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `filament_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `filament_id` int(11) NOT NULL,
  `change_type` varchar(24) NOT NULL,
  `grams` decimal(10,2) NOT NULL,
  `balance_after` decimal(10,2) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `note` varchar(255) DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_fil_log_filament` (`filament_id`),
  KEY `fk_fil_log_order` (`order_id`),
  CONSTRAINT `fk_fil_log_filament` FOREIGN KEY (`filament_id`) REFERENCES `filaments` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fil_log_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=72 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `filament_logs`
--

LOCK TABLES `filament_logs` WRITE;
/*!40000 ALTER TABLE `filament_logs` DISABLE KEYS */;
INSERT INTO `filament_logs` VALUES
(1,1,'ADD',2000.00,2000.00,NULL,'Initial studio spool inventory','2026-12-13 13:50:59'),
(2,2,'ADD',3000.00,3000.00,NULL,'Initial studio spool inventory','2026-12-13 13:50:59'),
(3,3,'ADD',2500.00,2500.00,NULL,'Initial studio spool inventory','2026-12-13 13:50:59'),
(4,4,'ADD',1500.00,1500.00,NULL,'Initial studio spool inventory','2026-12-13 13:50:59'),
(5,5,'ADD',1800.00,1800.00,NULL,'Initial studio spool inventory','2026-12-13 13:50:59'),
(6,6,'ADD',1000.00,1000.00,NULL,'Initial studio spool inventory','2026-12-13 13:50:59'),
(7,7,'ADD',1200.00,1200.00,NULL,'Initial studio spool inventory','2026-12-13 13:50:59'),
(9,8,'ADJUST',0.00,0.00,NULL,'Storefront availability toggled','2026-12-13 14:07:12'),
(10,8,'ADJUST',0.00,0.00,NULL,'Storefront availability toggled','2026-12-13 14:07:16'),
(11,7,'ORDER_USAGE',-40.00,1160.00,NULL,'Order SP-20261213-103 print consumption','2026-12-13 14:20:52'),
(22,7,'ORDER_USAGE',-40.00,1120.00,NULL,'Order SP-20261215-102 print consumption','2026-12-15 00:11:00');
/*!40000 ALTER TABLE `filament_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `filaments`
--

DROP TABLE IF EXISTS `filaments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `filaments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `filament_type` varchar(64) NOT NULL,
  `colour_name` varchar(80) NOT NULL,
  `hex_code` varchar(16) NOT NULL DEFAULT '#0D253F',
  `total_grams` decimal(10,2) NOT NULL DEFAULT 0.00,
  `used_grams` decimal(10,2) NOT NULL DEFAULT 0.00,
  `remaining_grams` decimal(10,2) NOT NULL DEFAULT 0.00,
  `is_available` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_filament_type_colour` (`filament_type`,`colour_name`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `filaments`
--

LOCK TABLES `filaments` WRITE;
/*!40000 ALTER TABLE `filaments` DISABLE KEYS */;
INSERT INTO `filaments` VALUES
(1,'PLA+','Midnight Navy','#0D253F',2000.00,0.00,2000.00,1,'2026-12-13 13:50:59','2026-12-13 13:50:59'),
(2,'PLA+','Matte Obsidian Black','#1C1F26',3000.00,0.00,3000.00,1,'2026-12-13 13:50:59','2026-12-13 13:50:59'),
(3,'PLA+','Pearl Ivory White','#F4F1EA',2500.00,0.00,2500.00,1,'2026-12-13 13:50:59','2026-12-13 13:50:59'),
(4,'Silk PLA','Champagne Gold','#C5A059',1500.00,0.00,1500.00,1,'2026-12-13 13:50:59','2026-12-13 13:50:59'),
(5,'PETG','Titanium Silver','#94A3B8',1800.00,0.00,1800.00,1,'2026-12-13 13:50:59','2026-12-13 13:50:59'),
(6,'PLA+','Sakura Blush','#E8B4BC',1000.00,0.00,1000.00,1,'2026-12-13 13:50:59','2026-12-13 13:50:59'),
(7,'PETG','Carbon Charcoal','#2D3748',1200.00,80.00,1120.00,1,'2026-12-13 13:50:59','2026-12-17 23:02:30'),
(8,'Silk PLA','Emerald Jade','#0F766E',0.00,0.00,0.00,0,'2026-12-13 13:50:59','2026-12-13 13:50:59');
/*!40000 ALTER TABLE `filaments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hero_slides`
--

DROP TABLE IF EXISTS `hero_slides`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `hero_slides` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `season_tag` varchar(80) NOT NULL,
  `badge_text` varchar(80) NOT NULL,
  `title` varchar(180) NOT NULL,
  `subtitle` text NOT NULL,
  `cta_text` varchar(80) NOT NULL DEFAULT 'Explore Collection',
  `linked_sku` varchar(40) DEFAULT '',
  `image_url` varchar(500) NOT NULL,
  `theme` varchar(40) NOT NULL DEFAULT 'navy-atelier',
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 1,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hero_slides`
--

LOCK TABLES `hero_slides` WRITE;
/*!40000 ALTER TABLE `hero_slides` DISABLE KEYS */;
INSERT INTO `hero_slides` VALUES
(1,'Winter & Festive Collection','NEW ARRIVALS','Clean & Custom 3D Printed Products','Explore photo lamps, desk organisers, keychains, and useful accessories printed in your choice of live filament colours.','Explore Products','HWD-SFD-001','/static/media/products/HWD-SFD-001/img_01.webp','navy-atelier',1,1,'2026-12-13 15:57:17'),
(2,'Personalised Gifts','CUSTOM EDITION','Custom Photo Lamps & Name Gifts','Add your custom name or favourite photos to glowing lamps and nameplates made carefully in our Mumbai studio.','Customise Yours','HWD-PLP-001','/static/media/products/HWD-PLP-001/img_01.webp','festive-gold',1,2,'2026-12-13 15:57:17'),
(3,'Tech & Desk Setup','POPULAR PICKS','Strong PC & Desk Accessories','GPU support stands, modular desk trays, and custom-sized 3D prints made to your exact millimetre requirements.','Browse Tech Items','TPC-GPU-002','/static/media/products/TPC-GPU-002/img_01.webp','winter-frost',1,3,'2026-12-13 15:57:17');
/*!40000 ALTER TABLE `hero_slides` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventory_alerts`
--

DROP TABLE IF EXISTS `inventory_alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_alerts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `sku` varchar(40) NOT NULL,
  `product_name` varchar(180) NOT NULL,
  `stock_qty` int(11) NOT NULL DEFAULT 0,
  `threshold` int(11) NOT NULL DEFAULT 3,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_inv_alert_prod_status` (`product_id`,`status`),
  KEY `idx_inv_alert_status_created` (`status`,`created_at`),
  CONSTRAINT `fk_inv_alert_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventory_alerts`
--

LOCK TABLES `inventory_alerts` WRITE;
/*!40000 ALTER TABLE `inventory_alerts` DISABLE KEYS */;
INSERT INTO `inventory_alerts` VALUES
(1,9,'HWD-PLP-001','Personalized Lamp',1,3,'active','2026-12-25 14:30:11',NULL,'2026-12-25 14:58:09');
/*!40000 ALTER TABLE `inventory_alerts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventory_logs`
--

DROP TABLE IF EXISTS `inventory_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `sku` varchar(40) NOT NULL,
  `product_name` varchar(180) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `order_no` varchar(40) DEFAULT '',
  `change_type` varchar(32) NOT NULL,
  `qty_change` int(11) NOT NULL,
  `stock_after` int(11) NOT NULL,
  `reason` varchar(255) DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_inv_log_product` (`product_id`),
  KEY `fk_inv_log_order` (`order_id`),
  KEY `idx_inv_log_created` (`created_at`),
  CONSTRAINT `fk_inv_log_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_inv_log_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=72 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventory_logs`
--

LOCK TABLES `inventory_logs` WRITE;
/*!40000 ALTER TABLE `inventory_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `inventory_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoice_deliveries`
--

DROP TABLE IF EXISTS `invoice_deliveries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `invoice_deliveries` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `invoice_id` int(11) NOT NULL,
  `channel` varchar(24) NOT NULL,
  `recipient` varchar(180) NOT NULL,
  `status` varchar(24) NOT NULL,
  `error_message` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_inv_deliv_invoice` (`invoice_id`),
  CONSTRAINT `fk_inv_deliv_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoice_deliveries`
--

LOCK TABLES `invoice_deliveries` WRITE;
/*!40000 ALTER TABLE `invoice_deliveries` DISABLE KEYS */;
INSERT INTO `invoice_deliveries` VALUES
(8,36,'email','ayubmohideen@gmail.com','Sent','','2026-12-17 22:23:12');
/*!40000 ALTER TABLE `invoice_deliveries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoices`
--

DROP TABLE IF EXISTS `invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `invoices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `invoice_no` varchar(32) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `order_no` varchar(40) DEFAULT '',
  `customer_id` int(11) DEFAULT NULL,
  `invoice_date` varchar(20) NOT NULL,
  `customer_name` varchar(140) NOT NULL,
  `customer_email` varchar(160) DEFAULT '',
  `customer_phone` varchar(32) NOT NULL,
  `customer_address` text NOT NULL,
  `customer_gst` varchar(32) DEFAULT '',
  `items_json` text NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `discount_total` decimal(10,2) NOT NULL DEFAULT 0.00,
  `gst_applied` tinyint(1) NOT NULL DEFAULT 1,
  `gst_percent` decimal(5,2) NOT NULL DEFAULT 18.00,
  `gst_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `round_off` decimal(6,2) NOT NULL DEFAULT 0.00,
  `final_amount` decimal(10,2) NOT NULL,
  `payable_words` varchar(255) NOT NULL,
  `payment_status` varchar(32) NOT NULL DEFAULT 'Pending',
  `pdf_filename` varchar(120) NOT NULL,
  `pdf_path` varchar(500) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoice_no` (`invoice_no`),
  KEY `fk_inv_order` (`order_id`),
  KEY `fk_inv_customer` (`customer_id`),
  CONSTRAINT `fk_inv_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_inv_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=153 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoices`
--

LOCK TABLES `invoices` WRITE;
/*!40000 ALTER TABLE `invoices` DISABLE KEYS */;
INSERT INTO `invoices` VALUES
(3,'101',2,'SP-20261213-101',2,'13/12/2026','ayub','ayubmohideen@gmail.com','8108092224','Crescent High School Road, Azad Nagar, opp. Royal Palace Hall, Pailipada, Trombay, Mumbai, Maharashtra 400088','','[{\"product_id\": 20, \"sku\": \"KCT-WDK-001\", \"product_name\": \"Web Developer Keychain\", \"description\": \"[KCT-WDK-001] Web Developer Keychain\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 299.0, \"line_total\": 299.0}]',299.00,0.00,1,18.00,53.82,0.18,353.00,'Three Hundred Fifty Three','Pending','invoice101131226.pdf','C:\\Users\\ayubm\\OneDrive\\Desktop\\sp2\\invoices\\invoice101131226.pdf','2026-12-13 14:13:48'),
(36,'102',19,'SP-20261215-102',2,'15/12/2026','ayub','ayubmohideen@gmail.com','8108092224','Crescent High School Road, Azad Nagar, opp. Royal Palace Hall, Pailipada, Trombay, Mumbai, Maharashtra 400088','','[{\"product_id\": 3, \"sku\": \"HWD-DNP-001\", \"product_name\": \"Dual Name Print\", \"description\": \"[HWD-DNP-001] Dual Name Print\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 799.0, \"line_total\": 799.0}, {\"product_id\": 2, \"sku\": \"HWD-BWD-001\", \"product_name\": \"Birds Wall Decor\", \"description\": \"[HWD-BWD-001] Birds Wall Decor\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 849.0, \"line_total\": 849.0}, {\"product_id\": 4, \"sku\": \"HWD-LBX-001\", \"product_name\": \"Name Plate Light Box\", \"description\": \"[HWD-LBX-001] Name Plate Light Box\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 1499.0, \"line_total\": 1499.0}, {\"product_id\": 20, \"sku\": \"KCT-WDK-001\", \"product_name\": \"Web Developer Keychain\", \"description\": \"[KCT-WDK-001] Web Developer Keychain\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 299.0, \"line_total\": 299.0}, {\"product_id\": 30, \"sku\": \"ORG-GRD-001\", \"product_name\": \"Custom Gridfinity Organizer\", \"description\": \"[ORG-GRD-001] Custom Gridfinity Organizer\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 1399.0, \"line_total\": 1399.0}, {\"product_id\": 19, \"sku\": \"KCT-QRT-001\", \"product_name\": \"QR Tag\", \"description\": \"[KCT-QRT-001] QR Tag\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 349.0, \"line_total\": 349.0}]',5194.00,0.00,1,18.00,934.92,-3.92,6125.00,'Six Thousand One Hundred Twenty Five','Pending','invoice102151226.pdf','C:\\Users\\ayubm\\OneDrive\\Desktop\\sp2\\invoices\\invoice102151226.pdf','2026-12-15 00:18:46'),
(37,'103',20,'SP-20261215-103',2,'15/12/2026','ayub','ayubmohideen@gmail.com','8108092224','Crescent High School Road, Azad Nagar, opp. Royal Palace Hall, Pailipada, Trombay, Mumbai, Maharashtra 400088','','[{\"product_id\": 3, \"sku\": \"HWD-DNP-001\", \"product_name\": \"Dual Name Print\", \"description\": \"[HWD-DNP-001] Dual Name Print\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 3, \"unit_price\": 799.0, \"line_total\": 2397.0}]',2397.00,0.00,1,18.00,431.46,-3.46,2825.00,'Two Thousand Eight Hundred Twenty Five','Pending','invoice103151226.pdf','C:\\Users\\ayubm\\OneDrive\\Desktop\\sp2\\invoices\\invoice103151226.pdf','2026-12-15 00:28:17'),
(38,'104',21,'SP-20261215-104',2,'15/12/2026','ayub','ayubmohideen@gmail.com','8108092224','Crescent High School Road, Azad Nagar, opp. Royal Palace Hall, Pailipada, Trombay, Mumbai, Maharashtra 400088','','[{\"product_id\": 4, \"sku\": \"HWD-LBX-001\", \"product_name\": \"Name Plate Light Box\", \"description\": \"[HWD-LBX-001] Name Plate Light Box\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 2, \"unit_price\": 1499.0, \"line_total\": 2998.0}, {\"product_id\": 19, \"sku\": \"KCT-QRT-001\", \"product_name\": \"QR Tag\", \"description\": \"[KCT-QRT-001] QR Tag\", \"filament_id\": 7, \"selected_colour\": \"Carbon Charcoal (PETG)\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 349.0, \"line_total\": 349.0}]',3347.00,0.00,1,18.00,602.46,-0.46,3949.00,'Three Thousand Nine Hundred Forty Nine','Pending','invoice104151226.pdf','C:\\Users\\ayubm\\OneDrive\\Desktop\\sp2\\invoices\\invoice104151226.pdf','2026-12-15 18:04:15'),
(123,'105',NULL,'',2,'18/12/2026','ayub','ayubmohideen@gmail.com','8108092224','Crescent High School Road, Azad Nagar, opp. Royal Palace Hall, Pailipada, Trombay\nmumbai, Maharashtra - 400088','','[{\"sku\": \"\", \"product_code\": \"\", \"product_name\": \"wgaa\", \"description\": \"wgaa\", \"selected_colour\": \"\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 0.0, \"gross_amount\": 0.0, \"discount_amount\": 0.0, \"discount_percent\": 0.0, \"line_total\": 0.0}, {\"sku\": \"\", \"product_code\": \"\", \"product_name\": \"wer\", \"description\": \"wer\", \"selected_colour\": \"\", \"custom_name_text\": \"\", \"qty\": 1, \"unit_price\": 0.0, \"gross_amount\": 0.0, \"discount_amount\": 0.0, \"discount_percent\": 0.0, \"line_total\": 0.0}]',0.00,0.00,1,18.00,0.00,0.00,0.00,'Zero','Pending','invoice105181226.pdf','C:\\Users\\ayubm\\OneDrive\\Desktop\\sp2\\invoices\\invoice105181226.pdf','2026-12-18 00:07:45');
/*!40000 ALTER TABLE `invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `order_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `sku` varchar(40) NOT NULL,
  `product_name` varchar(180) NOT NULL,
  `filament_id` int(11) DEFAULT NULL,
  `selected_colour` varchar(100) NOT NULL,
  `custom_name_text` varchar(160) DEFAULT '',
  `qty` int(11) NOT NULL DEFAULT 1,
  `unit_price` decimal(10,2) NOT NULL,
  `line_total` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_order_items_order` (`order_id`),
  KEY `fk_order_items_product` (`product_id`),
  KEY `fk_order_items_filament` (`filament_id`),
  CONSTRAINT `fk_order_items_filament` FOREIGN KEY (`filament_id`) REFERENCES `filaments` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_items_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=77 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES
(2,2,20,'KCT-WDK-001','Web Developer Keychain',7,'Carbon Charcoal (PETG)','',1,299.00,299.00),
(19,19,3,'HWD-DNP-001','Dual Name Print',7,'Carbon Charcoal (PETG)','',1,799.00,799.00),
(20,19,2,'HWD-BWD-001','Birds Wall Decor',7,'Carbon Charcoal (PETG)','',1,849.00,849.00),
(21,19,4,'HWD-LBX-001','Name Plate Light Box',7,'Carbon Charcoal (PETG)','',1,1499.00,1499.00),
(22,19,20,'KCT-WDK-001','Web Developer Keychain',7,'Carbon Charcoal (PETG)','',1,299.00,299.00),
(23,19,30,'ORG-GRD-001','Custom Gridfinity Organizer',7,'Carbon Charcoal (PETG)','',1,1399.00,1399.00),
(24,19,19,'KCT-QRT-001','QR Tag',7,'Carbon Charcoal (PETG)','',1,349.00,349.00),
(25,20,3,'HWD-DNP-001','Dual Name Print',7,'Carbon Charcoal (PETG)','',3,799.00,2397.00),
(26,21,4,'HWD-LBX-001','Name Plate Light Box',7,'Carbon Charcoal (PETG)','',2,1499.00,2998.00),
(27,21,19,'KCT-QRT-001','QR Tag',7,'Carbon Charcoal (PETG)','',1,349.00,349.00);
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `order_no` varchar(40) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL DEFAULT 0.00,
  `gst_applied` tinyint(1) NOT NULL DEFAULT 1,
  `gst_percent` decimal(5,2) NOT NULL DEFAULT 18.00,
  `gst_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `round_off` decimal(6,2) NOT NULL DEFAULT 0.00,
  `final_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `payment_method` varchar(80) NOT NULL DEFAULT 'UPI',
  `payment_status` varchar(32) NOT NULL DEFAULT 'Pending',
  `payment_expires_at` datetime DEFAULT NULL,
  `payment_verification_status` varchar(32) NOT NULL DEFAULT 'Pending Verification',
  `payment_verified_at` datetime DEFAULT NULL,
  `payment_admin_note` varchar(255) DEFAULT '',
  `order_status` varchar(40) NOT NULL DEFAULT 'Pending',
  `stock_deducted` tinyint(1) NOT NULL DEFAULT 1,
  `stock_restored` tinyint(1) NOT NULL DEFAULT 0,
  `filament_recorded` tinyint(1) NOT NULL DEFAULT 0,
  `filament_restored` tinyint(1) NOT NULL DEFAULT 0,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `fk_orders_customer` (`customer_id`),
  CONSTRAINT `fk_orders_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=69 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES
(2,'SP-20261213-101',2,299.00,1,18.00,53.82,0.18,353.00,'UPI','Pending','2026-12-17 15:23:52','Pending Verification',NULL,'','Pending',1,0,0,0,NULL,'2026-12-13 14:13:47','2026-12-17 20:48:52'),
(19,'SP-20261215-102',2,5194.00,1,18.00,934.92,-3.92,6125.00,'UPI','Pending','2026-12-14 18:53:45','Pending Verification',NULL,'','Pending',1,0,0,0,NULL,'2026-12-15 00:18:45','2026-12-15 00:18:45'),
(20,'SP-20261215-103',2,2397.00,1,18.00,431.46,-3.46,2825.00,'UPI','Pending','2026-12-14 19:03:16','Pending Verification',NULL,'','Pending',1,0,0,0,NULL,'2026-12-15 00:28:16','2026-12-15 00:28:16'),
(21,'SP-20261215-104',2,3347.00,1,18.00,602.46,-0.46,3949.00,'UPI','Pending','2026-12-15 12:39:14','Pending Verification',NULL,'','Pending',1,0,0,0,NULL,'2026-12-15 18:04:14','2026-12-15 18:04:14');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phone_otps`
--

DROP TABLE IF EXISTS `phone_otps`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phone_otps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `phone` varchar(32) NOT NULL,
  `otp_hash` varchar(255) NOT NULL,
  `expires_at` datetime NOT NULL,
  `verified` tinyint(1) NOT NULL DEFAULT 0,
  `verification_token` varchar(128) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_phone_otps_phone` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phone_otps`
--

LOCK TABLES `phone_otps` WRITE;
/*!40000 ALTER TABLE `phone_otps` DISABLE KEYS */;
INSERT INTO `phone_otps` VALUES
(2,'+918108092224','c5c1564b015110c57eb98144a2f7e593$c776044282badc120e8eae18de1da6e136bb222640036050e5d25cb66e80f7f4','2026-12-13 09:11:28',0,NULL,'2026-12-13 14:31:28');
/*!40000 ALTER TABLE `phone_otps` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_images`
--

DROP TABLE IF EXISTS `product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_images` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_prod_img_product` (`product_id`),
  CONSTRAINT `fk_prod_img_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=164 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_images`
--

LOCK TABLES `product_images` WRITE;
/*!40000 ALTER TABLE `product_images` DISABLE KEYS */;
INSERT INTO `product_images` VALUES
(1,1,'/static/media/products/HWD-ALD-001/img_01.webp',1,'2026-12-13 13:50:59'),
(2,1,'/static/media/products/HWD-ALD-001/img_02.webp',2,'2026-12-13 13:50:59'),
(3,1,'/static/media/products/HWD-ALD-001/img_03.webp',3,'2026-12-13 13:50:59'),
(4,1,'/static/media/products/HWD-ALD-001/img_04.webp',4,'2026-12-13 13:50:59'),
(5,2,'/static/media/products/HWD-BWD-001/img_01.webp',1,'2026-12-13 13:50:59'),
(6,2,'/static/media/products/HWD-BWD-001/img_02.webp',2,'2026-12-13 13:50:59'),
(7,2,'/static/media/products/HWD-BWD-001/img_03.webp',3,'2026-12-13 13:50:59'),
(8,2,'/static/media/products/HWD-BWD-001/img_04.webp',4,'2026-12-13 13:50:59'),
(9,3,'/static/media/products/HWD-DNP-001/img_01.webp',1,'2026-12-13 13:50:59'),
(10,3,'/static/media/products/HWD-DNP-001/img_02.webp',2,'2026-12-13 13:50:59'),
(11,3,'/static/media/products/HWD-DNP-001/img_03.webp',3,'2026-12-13 13:50:59'),
(12,3,'/static/media/products/HWD-DNP-001/img_04.webp',4,'2026-12-13 13:50:59'),
(13,3,'/static/media/products/HWD-DNP-001/img_05.webp',5,'2026-12-13 13:50:59'),
(14,4,'/static/media/products/HWD-LBX-001/img_01.svg',1,'2026-12-13 13:50:59'),
(15,5,'/static/media/products/HWD-LMP-001/img_01.webp',1,'2026-12-13 13:50:59'),
(16,5,'/static/media/products/HWD-LMP-001/img_02.webp',2,'2026-12-13 13:50:59'),
(17,5,'/static/media/products/HWD-LMP-001/img_03.webp',3,'2026-12-13 13:50:59'),
(18,5,'/static/media/products/HWD-LMP-001/img_04.webp',4,'2026-12-13 13:50:59'),
(19,6,'/static/media/products/HWD-LTH-001/img_01.svg',1,'2026-12-13 13:50:59'),
(20,7,'/static/media/products/HWD-MFR-001/img_01.webp',1,'2026-12-13 13:50:59'),
(21,7,'/static/media/products/HWD-MFR-001/img_02.webp',2,'2026-12-13 13:50:59'),
(22,7,'/static/media/products/HWD-MFR-001/img_03.webp',3,'2026-12-13 13:50:59'),
(23,8,'/static/media/products/HWD-NWD-001/img_01.webp',1,'2026-12-13 13:50:59'),
(24,8,'/static/media/products/HWD-NWD-001/img_02.webp',2,'2026-12-13 13:50:59'),
(25,8,'/static/media/products/HWD-NWD-001/img_03.webp',3,'2026-12-13 13:50:59'),
(26,8,'/static/media/products/HWD-NWD-001/img_04.webp',4,'2026-12-13 13:50:59'),
(27,8,'/static/media/products/HWD-NWD-001/img_05.webp',5,'2026-12-13 13:50:59'),
(28,9,'/static/media/products/HWD-PLP-001/img_01.webp',1,'2026-12-13 13:50:59'),
(29,9,'/static/media/products/HWD-PLP-001/img_02.webp',2,'2026-12-13 13:50:59'),
(30,9,'/static/media/products/HWD-PLP-001/img_03.webp',3,'2026-12-13 13:50:59'),
(31,10,'/static/media/products/HWD-SFD-001/img_01.webp',1,'2026-12-13 13:50:59'),
(32,10,'/static/media/products/HWD-SFD-001/img_02.webp',2,'2026-12-13 13:50:59'),
(33,10,'/static/media/products/HWD-SFD-001/img_03.webp',3,'2026-12-13 13:50:59'),
(34,10,'/static/media/products/HWD-SFD-001/img_04.webp',4,'2026-12-13 13:50:59'),
(35,11,'/static/media/products/KCT-FLK-001/img_01.webp',1,'2026-12-13 13:50:59'),
(36,11,'/static/media/products/KCT-FLK-001/img_02.webp',2,'2026-12-13 13:50:59'),
(37,12,'/static/media/products/KCT-HLM-001/img_01.webp',1,'2026-12-13 13:50:59'),
(38,13,'/static/media/products/KCT-HLM-002/img_01.webp',1,'2026-12-13 13:50:59'),
(39,13,'/static/media/products/KCT-HLM-002/img_02.webp',2,'2026-12-13 13:50:59'),
(40,13,'/static/media/products/KCT-HLM-002/img_03.webp',3,'2026-12-13 13:50:59'),
(41,13,'/static/media/products/KCT-HLM-002/img_04.webp',4,'2026-12-13 13:50:59'),
(42,13,'/static/media/products/KCT-HLM-002/img_05.webp',5,'2026-12-13 13:50:59'),
(43,14,'/static/media/products/KCT-HLM-003/img_01.webp',1,'2026-12-13 13:50:59'),
(44,15,'/static/media/products/KCT-NFC-001/img_01.webp',1,'2026-12-13 13:50:59'),
(45,15,'/static/media/products/KCT-NFC-001/img_02.webp',2,'2026-12-13 13:50:59'),
(46,16,'/static/media/products/KCT-PRK-001/img_01.webp',1,'2026-12-13 13:50:59'),
(47,16,'/static/media/products/KCT-PRK-001/img_02.webp',2,'2026-12-13 13:50:59'),
(48,16,'/static/media/products/KCT-PRK-001/img_03.webp',3,'2026-12-13 13:50:59'),
(49,16,'/static/media/products/KCT-PRK-001/img_04.webp',4,'2026-12-13 13:50:59'),
(50,16,'/static/media/products/KCT-PRK-001/img_05.webp',5,'2026-12-13 13:50:59'),
(51,17,'/static/media/products/KCT-PRK-002/img_01.webp',1,'2026-12-13 13:50:59'),
(52,17,'/static/media/products/KCT-PRK-002/img_02.webp',2,'2026-12-13 13:50:59'),
(53,18,'/static/media/products/KCT-PUF-001/img_01.webp',1,'2026-12-13 13:50:59'),
(54,18,'/static/media/products/KCT-PUF-001/img_02.webp',2,'2026-12-13 13:50:59'),
(55,18,'/static/media/products/KCT-PUF-001/img_03.webp',3,'2026-12-13 13:50:59'),
(56,19,'/static/media/products/KCT-QRT-001/img_01.webp',1,'2026-12-13 13:50:59'),
(57,19,'/static/media/products/KCT-QRT-001/img_02.webp',2,'2026-12-13 13:50:59'),
(58,20,'/static/media/products/KCT-WDK-001/img_01.webp',1,'2026-12-13 13:50:59'),
(59,20,'/static/media/products/KCT-WDK-001/img_02.webp',2,'2026-12-13 13:50:59'),
(60,20,'/static/media/products/KCT-WDK-001/img_03.webp',3,'2026-12-13 13:50:59'),
(61,20,'/static/media/products/KCT-WDK-001/img_04.webp',4,'2026-12-13 13:50:59'),
(62,20,'/static/media/products/KCT-WDK-001/img_05.webp',5,'2026-12-13 13:50:59'),
(63,21,'/static/media/products/MCT-MDL-001/img_01.svg',1,'2026-12-13 13:50:59'),
(64,22,'/static/media/products/MCT-TOL-001/img_01.webp',1,'2026-12-13 13:50:59'),
(65,22,'/static/media/products/MCT-TOL-001/img_02.webp',2,'2026-12-13 13:50:59'),
(66,22,'/static/media/products/MCT-TOL-001/img_03.webp',3,'2026-12-13 13:50:59'),
(67,22,'/static/media/products/MCT-TOL-001/img_04.webp',4,'2026-12-13 13:50:59'),
(68,22,'/static/media/products/MCT-TOL-001/img_05.webp',5,'2026-12-13 13:50:59'),
(69,23,'/static/media/products/MCT-TOL-002/img_01.webp',1,'2026-12-13 13:50:59'),
(70,23,'/static/media/products/MCT-TOL-002/img_02.webp',2,'2026-12-13 13:50:59'),
(71,23,'/static/media/products/MCT-TOL-002/img_03.webp',3,'2026-12-13 13:50:59'),
(72,23,'/static/media/products/MCT-TOL-002/img_04.webp',4,'2026-12-13 13:50:59'),
(73,23,'/static/media/products/MCT-TOL-002/img_05.webp',5,'2026-12-13 13:50:59'),
(74,24,'/static/media/products/MCT-TOL-003/img_01.webp',1,'2026-12-13 13:50:59'),
(75,24,'/static/media/products/MCT-TOL-003/img_02.webp',2,'2026-12-13 13:50:59'),
(76,24,'/static/media/products/MCT-TOL-003/img_03.webp',3,'2026-12-13 13:50:59'),
(77,24,'/static/media/products/MCT-TOL-003/img_04.webp',4,'2026-12-13 13:50:59'),
(78,24,'/static/media/products/MCT-TOL-003/img_05.webp',5,'2026-12-13 13:50:59'),
(79,25,'/static/media/products/MCT-TOL-004/img_01.webp',1,'2026-12-13 13:50:59'),
(80,25,'/static/media/products/MCT-TOL-004/img_02.webp',2,'2026-12-13 13:50:59'),
(81,25,'/static/media/products/MCT-TOL-004/img_03.webp',3,'2026-12-13 13:50:59'),
(82,25,'/static/media/products/MCT-TOL-004/img_04.webp',4,'2026-12-13 13:50:59'),
(83,25,'/static/media/products/MCT-TOL-004/img_05.webp',5,'2026-12-13 13:50:59'),
(84,26,'/static/media/products/MCT-YRN-001/img_01.svg',1,'2026-12-13 13:50:59'),
(85,27,'/static/media/products/ORG-AOR-001/img_01.svg',1,'2026-12-13 13:50:59'),
(86,28,'/static/media/products/ORG-DSK-001/img_01.webp',1,'2026-12-13 13:50:59'),
(87,28,'/static/media/products/ORG-DSK-001/img_02.webp',2,'2026-12-13 13:50:59'),
(88,28,'/static/media/products/ORG-DSK-001/img_03.webp',3,'2026-12-13 13:50:59'),
(89,28,'/static/media/products/ORG-DSK-001/img_04.webp',4,'2026-12-13 13:50:59'),
(90,29,'/static/media/products/ORG-DSK-002/img_01.svg',1,'2026-12-13 13:50:59'),
(91,30,'/static/media/products/ORG-GRD-001/img_01.webp',1,'2026-12-13 13:50:59'),
(92,30,'/static/media/products/ORG-GRD-001/img_02.webp',2,'2026-12-13 13:50:59'),
(93,30,'/static/media/products/ORG-GRD-001/img_03.webp',3,'2026-12-13 13:50:59'),
(94,30,'/static/media/products/ORG-GRD-001/img_04.webp',4,'2026-12-13 13:50:59'),
(95,30,'/static/media/products/ORG-GRD-001/img_05.webp',5,'2026-12-13 13:50:59'),
(96,31,'/static/media/products/ORG-TRB-001/img_01.webp',1,'2026-12-13 13:50:59'),
(97,31,'/static/media/products/ORG-TRB-001/img_02.webp',2,'2026-12-13 13:50:59'),
(98,31,'/static/media/products/ORG-TRB-001/img_03.webp',3,'2026-12-13 13:50:59'),
(99,31,'/static/media/products/ORG-TRB-001/img_04.webp',4,'2026-12-13 13:50:59'),
(100,31,'/static/media/products/ORG-TRB-001/img_05.webp',5,'2026-12-13 13:50:59'),
(101,32,'/static/media/products/ORG-TRT-001/img_01.webp',1,'2026-12-13 13:50:59'),
(102,32,'/static/media/products/ORG-TRT-001/img_02.webp',2,'2026-12-13 13:50:59'),
(103,33,'/static/media/products/ORG-TRT-002/img_01.webp',1,'2026-12-13 13:50:59'),
(104,34,'/static/media/products/ORG-TRT-003/img_01.webp',1,'2026-12-13 13:50:59'),
(105,34,'/static/media/products/ORG-TRT-003/img_02.webp',2,'2026-12-13 13:50:59'),
(106,34,'/static/media/products/ORG-TRT-003/img_03.webp',3,'2026-12-13 13:50:59'),
(107,34,'/static/media/products/ORG-TRT-003/img_04.webp',4,'2026-12-13 13:50:59'),
(108,34,'/static/media/products/ORG-TRT-003/img_05.webp',5,'2026-12-13 13:50:59'),
(109,35,'/static/media/products/ORG-TRT-004/img_01.webp',1,'2026-12-13 13:50:59'),
(110,35,'/static/media/products/ORG-TRT-004/img_02.webp',2,'2026-12-13 13:50:59'),
(111,35,'/static/media/products/ORG-TRT-004/img_03.webp',3,'2026-12-13 13:50:59'),
(112,35,'/static/media/products/ORG-TRT-004/img_04.webp',4,'2026-12-13 13:50:59'),
(113,36,'/static/media/products/ORG-TRT-005/img_01.webp',1,'2026-12-13 13:50:59'),
(114,36,'/static/media/products/ORG-TRT-005/img_02.webp',2,'2026-12-13 13:50:59'),
(115,37,'/static/media/products/RDS-BMK-001/img_01.svg',1,'2026-12-13 13:50:59'),
(116,38,'/static/media/products/RDS-BMK-002/img_01.webp',1,'2026-12-13 13:50:59'),
(117,38,'/static/media/products/RDS-BMK-002/img_02.webp',2,'2026-12-13 13:50:59'),
(118,38,'/static/media/products/RDS-BMK-002/img_03.webp',3,'2026-12-13 13:50:59'),
(119,38,'/static/media/products/RDS-BMK-002/img_04.webp',4,'2026-12-13 13:50:59'),
(120,38,'/static/media/products/RDS-BMK-002/img_05.webp',5,'2026-12-13 13:50:59'),
(121,39,'/static/media/products/RDS-BMS-001/img_01.webp',1,'2026-12-13 13:50:59'),
(122,39,'/static/media/products/RDS-BMS-001/img_02.webp',2,'2026-12-13 13:50:59'),
(123,39,'/static/media/products/RDS-BMS-001/img_03.webp',3,'2026-12-13 13:50:59'),
(124,40,'/static/media/products/RDS-BST-001/img_01.webp',1,'2026-12-13 13:50:59'),
(125,40,'/static/media/products/RDS-BST-001/img_02.webp',2,'2026-12-13 13:50:59'),
(126,40,'/static/media/products/RDS-BST-001/img_03.webp',3,'2026-12-13 13:50:59'),
(127,40,'/static/media/products/RDS-BST-001/img_04.webp',4,'2026-12-13 13:50:59'),
(128,40,'/static/media/products/RDS-BST-001/img_05.webp',5,'2026-12-13 13:50:59'),
(129,41,'/static/media/products/TPC-CFC-001/img_01.webp',1,'2026-12-13 13:50:59'),
(130,41,'/static/media/products/TPC-CFC-001/img_02.webp',2,'2026-12-13 13:50:59'),
(131,41,'/static/media/products/TPC-CFC-001/img_03.webp',3,'2026-12-13 13:50:59'),
(132,41,'/static/media/products/TPC-CFC-001/img_04.webp',4,'2026-12-13 13:50:59'),
(133,41,'/static/media/products/TPC-CFC-001/img_05.webp',5,'2026-12-13 13:50:59'),
(134,41,'/static/media/products/TPC-CFC-001/img_06.webp',6,'2026-12-13 13:50:59'),
(135,41,'/static/media/products/TPC-CFC-001/img_07.webp',7,'2026-12-13 13:50:59'),
(136,41,'/static/media/products/TPC-CFC-001/img_08.webp',8,'2026-12-13 13:50:59'),
(137,41,'/static/media/products/TPC-CFC-001/img_09.webp',9,'2026-12-13 13:50:59'),
(138,42,'/static/media/products/TPC-GPU-001/img_01.webp',1,'2026-12-13 13:50:59'),
(139,42,'/static/media/products/TPC-GPU-001/img_02.webp',2,'2026-12-13 13:50:59'),
(140,42,'/static/media/products/TPC-GPU-001/img_03.webp',3,'2026-12-13 13:50:59'),
(141,42,'/static/media/products/TPC-GPU-001/img_04.webp',4,'2026-12-13 13:50:59'),
(142,42,'/static/media/products/TPC-GPU-001/img_05.webp',5,'2026-12-13 13:50:59'),
(143,43,'/static/media/products/TPC-GPU-002/img_01.webp',1,'2026-12-13 13:50:59'),
(144,43,'/static/media/products/TPC-GPU-002/img_02.webp',2,'2026-12-13 13:50:59'),
(145,43,'/static/media/products/TPC-GPU-002/img_03.webp',3,'2026-12-13 13:50:59'),
(146,43,'/static/media/products/TPC-GPU-002/img_04.webp',4,'2026-12-13 13:50:59'),
(147,43,'/static/media/products/TPC-GPU-002/img_05.webp',5,'2026-12-13 13:50:59'),
(148,44,'/static/media/products/TPC-GPU-003/img_01.svg',1,'2026-12-13 13:50:59'),
(149,45,'/static/media/products/TPC-IEM-001/img_01.webp',1,'2026-12-13 13:50:59'),
(150,46,'/static/media/products/TPC-IOS-001/img_01.svg',1,'2026-12-13 13:50:59'),
(151,47,'/static/media/products/TPC-KBR-001/img_01.png',1,'2026-12-13 13:50:59'),
(152,48,'/static/media/products/TPC-PHC-001/img_01.webp',1,'2026-12-13 13:50:59'),
(153,48,'/static/media/products/TPC-PHC-001/img_02.webp',2,'2026-12-13 13:50:59'),
(154,48,'/static/media/products/TPC-PHC-001/img_03.webp',3,'2026-12-13 13:50:59'),
(155,48,'/static/media/products/TPC-PHC-001/img_04.webp',4,'2026-12-13 13:50:59'),
(156,48,'/static/media/products/TPC-PHC-001/img_05.webp',5,'2026-12-13 13:50:59'),
(157,49,'/static/media/products/TPC-PHS-001/img_01.svg',1,'2026-12-13 13:50:59'),
(158,50,'/static/media/products/TPC-TBS-001/img_01.webp',1,'2026-12-13 13:50:59'),
(159,50,'/static/media/products/TPC-TBS-001/img_02.webp',2,'2026-12-13 13:50:59'),
(160,50,'/static/media/products/TPC-TBS-001/img_03.webp',3,'2026-12-13 13:50:59'),
(161,50,'/static/media/products/TPC-TBS-001/img_04.webp',4,'2026-12-13 13:50:59'),
(162,50,'/static/media/products/TPC-TBS-001/img_05.webp',5,'2026-12-13 13:50:59'),
(163,51,'/static/media/products/TPC-TBS-002/img_01.webp',1,'2026-12-13 13:50:59');
/*!40000 ALTER TABLE `product_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_reviews`
--

DROP TABLE IF EXISTS `product_reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_reviews` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) DEFAULT NULL,
  `customer_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `customer_name` varchar(140) NOT NULL,
  `rating` tinyint(4) NOT NULL,
  `review_text` text NOT NULL,
  `is_approved` tinyint(1) NOT NULL DEFAULT 0,
  `allow_duplicate` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_rev_product` (`product_id`),
  KEY `fk_rev_customer` (`customer_id`),
  KEY `fk_rev_order` (`order_id`),
  KEY `idx_rev_approved` (`is_approved`,`created_at`),
  CONSTRAINT `fk_rev_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rev_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rev_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_reviews`
--

LOCK TABLES `product_reviews` WRITE;
/*!40000 ALTER TABLE `product_reviews` DISABLE KEYS */;
INSERT INTO `product_reviews` VALUES
(2,20,2,2,'ayub',5,'perfect!!!',1,0,'2026-12-14 06:46:50');
/*!40000 ALTER TABLE `product_reviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_slug_redirects`
--

DROP TABLE IF EXISTS `product_slug_redirects`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_slug_redirects` (
  `old_slug` varchar(200) NOT NULL,
  `product_id` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`old_slug`),
  KEY `fk_slug_redir_product` (`product_id`),
  CONSTRAINT `fk_slug_redir_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_slug_redirects`
--

LOCK TABLES `product_slug_redirects` WRITE;
/*!40000 ALTER TABLE `product_slug_redirects` DISABLE KEYS */;
/*!40000 ALTER TABLE `product_slug_redirects` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `products` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `sku` varchar(40) NOT NULL,
  `slug` varchar(200) NOT NULL,
  `name` varchar(180) NOT NULL,
  `category` varchar(120) NOT NULL,
  `description` text NOT NULL,
  `features_json` text NOT NULL,
  `mrp` decimal(10,2) NOT NULL DEFAULT 0.00,
  `selling_price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `discount_percent` decimal(5,2) NOT NULL DEFAULT 0.00,
  `dim_x_mm` decimal(8,2) NOT NULL DEFAULT 50.00,
  `dim_y_mm` decimal(8,2) NOT NULL DEFAULT 50.00,
  `dim_z_mm` decimal(8,2) NOT NULL DEFAULT 50.00,
  `weight_grams` decimal(8,2) NOT NULL DEFAULT 0.00,
  `allow_colour_custom` tinyint(1) NOT NULL DEFAULT 1,
  `allow_name_custom` tinyint(1) NOT NULL DEFAULT 0,
  `customisation_options_json` text NOT NULL,
  `stock_qty` int(11) NOT NULL DEFAULT 10,
  `in_stock` tinyint(1) NOT NULL DEFAULT 1,
  `is_new_arrival` tinyint(1) NOT NULL DEFAULT 0,
  `is_featured` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `sku` (`sku`),
  UNIQUE KEY `uq_products_slug` (`slug`),
  KEY `idx_products_category` (`category`),
  KEY `idx_products_active_stock` (`is_active`,`in_stock`)
) ENGINE=InnoDB AUTO_INCREMENT=91 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES
(1,'HWD-ALD-001','alphabet-decor','Alphabet Decor','Home & Wall Decor','Precision-extruded 3D geometric alphabet letters with modular internal organizer recesses. Ideal for luxury bookshelves, nursery monograms, and studio signage.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',840.00,699.00,16.80,160.00,140.00,45.00,185.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',14,1,0,0,1,'2026-12-13 13:50:59','2026-12-25 14:58:09'),
(2,'HWD-BWD-001','birds-wall-decor','Birds Wall Decor','Home & Wall Decor','Botanical silhouette wall sculpture depicting perched songbirds amidst delicate florals. Ultra-lightweight, gallery-ready matte finish with concealed mounting points.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',1020.00,849.00,16.80,160.00,140.00,45.00,185.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',9,1,1,1,1,'2026-12-13 13:50:59','2026-12-25 14:58:09'),
(3,'HWD-DNP-001','dual-name-print','Dual Name Print','Home & Wall Decor','Optical illusion dual-perspective 3D nameplate revealing two distinct names depending on your viewing angle—an unforgettable luxury anniversary or desk centerpiece.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',960.00,799.00,16.80,160.00,140.00,45.00,185.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',14,1,1,1,1,'2026-12-13 13:50:59','2026-12-15 00:28:16'),
(4,'HWD-LBX-001','name-plate-light-box','Name Plate Light Box','Home & Wall Decor','Bespoke backlit LED nameplate light box engineered with seamless perimeter light diffusion and USB-C power. Custom crafted for studios, gaming setups, and executive desks.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',1800.00,1499.00,16.70,160.00,140.00,45.00,185.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',5,1,1,1,1,'2026-12-13 13:50:59','2026-12-15 18:04:14'),
(5,'HWD-LMP-001','lamp','Lamp','Home & Wall Decor','Sculptural architectural table luminaire casting soft geometric warmth across your interior. Precision-printed lattice diffuser paired with a weighted minimalist base.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',2040.00,1699.00,16.70,160.00,140.00,45.00,185.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',7,1,0,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(6,'HWD-LTH-001','lithophane','Lithophane','Home & Wall Decor','High-resolution 0.12mm curved lithophane sculpture that transforms your cherished photograph into glowing porcelain-like depth when illuminated.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',1560.00,1299.00,16.70,160.00,140.00,45.00,185.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',12,1,1,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(7,'HWD-MFR-001','mini-frame','Mini Frame','Home & Wall Decor','Ornate miniature baroque picture frame crafted with crisp relief detailing. Perfect for Polaroids, desk portraits, and heirloom curio displays.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',660.00,549.00,16.80,160.00,140.00,45.00,185.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',16,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(8,'HWD-NWD-001','name-wall-decor','Name Wall Decor','Home & Wall Decor','Custom monogrammed initial & full-name wall relief sculpture with clean bevelled edges. Designed for luxury bedroom walls, studio backdrops, and gifting.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',1140.00,949.00,16.80,160.00,140.00,45.00,185.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',15,1,1,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(9,'HWD-PLP-001','personalized-lamp','Personalized Lamp','Home & Wall Decor','Four-panel bespoke lithophane lantern personalized with up to four portraits. Hand-finished in our Mumbai atelier with warm LED core and seamless magnetic lid.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',2640.00,2199.00,16.70,160.00,140.00,45.00,185.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',1,1,1,1,1,'2026-12-13 13:50:59','2026-12-25 14:58:09'),
(10,'HWD-SFD-001','snowflake-decor','Snowflake Decor','Home & Wall Decor','Curated winter collection of crystalline geometric snowflake ornaments. Razor-sharp symmetry in shimmering frost-pearl filament for festive trees and window displays.','[\"0.12mm ultra-fine layer precision\", \"Rich studio-grade matte & silk finish\", \"Hand-inspected in our Mumbai workshop\", \"Ready to display or gift\"]',600.00,499.00,16.80,160.00,140.00,45.00,185.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',25,1,1,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(11,'KCT-FLK-001','floral-alphabet-keychain','Floral Alphabet Keychain','Keychains & Tags','Botanical embossed monogram keychain featuring delicate raised floral motifs across any letter A–Z, finished with premium gunmetal split-ring hardware.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',309.00,249.00,19.40,58.00,32.00,6.00,18.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',30,1,1,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(12,'KCT-HLM-001','dirt-bike-helmet-keychain','Dirt Bike Helmet Keychain','Keychains & Tags','Miniature MX dirt bike helmet keyring with sculpted peak visor and aggressive vent geometry—crafted in durable PETG for riders and motorsport enthusiasts.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',359.00,299.00,16.70,58.00,32.00,6.00,18.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',20,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(13,'KCT-HLM-002','normal-helmet-keychain','Normal Helmet Keychain','Keychains & Tags','Precision-scaled classic full-face motorcycle helmet keychain with articulated visor styling and crisp racing contour lines.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',359.00,299.00,16.70,58.00,32.00,6.00,18.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',22,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(14,'KCT-HLM-003','dual-color-helmet-keychain','Dual Color Helmet Keychain','Keychains & Tags','Sleek two-tone flat-profile helmet keyring engineered for pocket comfort and bold contrast detailing.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',339.00,279.00,17.70,58.00,32.00,6.00,18.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',18,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(15,'KCT-NFC-001','nfc-enabled-keychain','NFC Enabled Keychain','Keychains & Tags','Smart NFC-enabled luxury keychain housing an embedded contactless chip—tap any smartphone to share your portfolio, Instagram, Wi-Fi, or digital business card.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',540.00,449.00,16.90,58.00,32.00,6.00,18.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',19,1,1,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(16,'KCT-PRK-001','block-3d-personalized-keychain','Block 3D Personalized Keychain','Keychains & Tags','Bold 3D sculptural block name keychain with raised typographic relief and custom dual-tone colorway.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',359.00,299.00,16.70,58.00,32.00,6.00,18.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',35,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(17,'KCT-PRK-002','dual-color-personalized-keychain','Dual Color Personalized Keychain','Keychains & Tags','Refined two-layer personalized name tag in crisp contrasting tones, ideal for corporate gifting, luggage, and everyday carry.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',329.00,269.00,18.20,58.00,32.00,6.00,18.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',32,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(18,'KCT-PUF-001','fluffy-alphabet-keychain','Fluffy Alphabet Keychain','Keychains & Tags','Sculpted soft-cushion \'puffer\' style A–Z alphabet charm with smooth rounded surfaces and contemporary tactile aesthetic.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',309.00,249.00,19.40,58.00,32.00,6.00,18.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',28,1,1,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(19,'KCT-QRT-001','qr-tag','QR Tag','Keychains & Tags','Custom-encoded physical QR luggage & key tag printed in high-contrast weatherproof PETG—links instantly to contact details, lost-and-found info, or URLs.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',420.00,349.00,16.90,58.00,32.00,6.00,18.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',22,1,0,1,1,'2026-12-13 13:50:59','2026-12-15 18:04:14'),
(20,'KCT-WDK-001','web-developer-keychain','Web Developer Keychain','Keychains & Tags','Minimalist developer & engineer edition keychains featuring crisp tech badges and clean code-inspired iconography.','[\"High-contrast crisp 3D relief\", \"Durable everyday-carry filament\", \"Includes rust-resistant keyring hardware\", \"Custom colourways from live filament stock\"]',359.00,299.00,16.70,58.00,32.00,6.00,18.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',23,1,0,0,1,'2026-12-13 13:50:59','2026-12-15 00:18:45'),
(21,'MCT-MDL-001','custom-3d-model','Custom 3D Model','Miscellaneous & Custom Tools','Send us your STL/STEP/3MF CAD file or custom concept. Printed on calibrated CoreXY systems up to 0.08mm precision with full quality inspection and GST billing.','[\"Calibrated dimensional accuracy\", \"Workshop-grade rigid polymer build\", \"Crisp embossed metric markings\", \"Customisable CAD dimensions on request\"]',1800.00,1499.00,16.70,140.00,75.00,18.00,95.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',99,1,0,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(22,'MCT-TOL-001','vernier-caliper','Vernier Caliper','Miscellaneous & Custom Tools','Precision-graduated dual-scale sliding Vernier caliper tool printed with crisp embossed millimeter markings for workshops and makers.','[\"Calibrated dimensional accuracy\", \"Workshop-grade rigid polymer build\", \"Crisp embossed metric markings\", \"Customisable CAD dimensions on request\"]',540.00,449.00,16.90,140.00,75.00,18.00,95.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',14,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(23,'MCT-TOL-002','right-angle-metric-tool','Right Angle Metric Tool','Miscellaneous & Custom Tools','160mm × 230mm right-angle metric carpenter & maker square calibrated for true 90-degree alignment and layout marking.','[\"Calibrated dimensional accuracy\", \"Workshop-grade rigid polymer build\", \"Crisp embossed metric markings\", \"Customisable CAD dimensions on request\"]',600.00,499.00,16.80,140.00,75.00,18.00,95.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',11,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(24,'MCT-TOL-003','circle-finder','Circle Finder','Miscellaneous & Custom Tools','Optical-alignment circle center finder gauge for woodturning, craft fabrication, and precision mechanical layout.','[\"Calibrated dimensional accuracy\", \"Workshop-grade rigid polymer build\", \"Crisp embossed metric markings\", \"Customisable CAD dimensions on request\"]',480.00,399.00,16.90,140.00,75.00,18.00,95.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',16,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(25,'MCT-TOL-004','medium-circle-centre-finder','Medium Circle Centre Finder','Miscellaneous & Custom Tools','Medium-format circle center locator with integrated diameter indexing slots for rapid, repeatable workshop accuracy.','[\"Calibrated dimensional accuracy\", \"Workshop-grade rigid polymer build\", \"Crisp embossed metric markings\", \"Customisable CAD dimensions on request\"]',510.00,429.00,15.90,140.00,75.00,18.00,95.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',13,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(26,'MCT-YRN-001','yarn-roller','Yarn Roller','Miscellaneous & Custom Tools','Silky geared mechanical yarn winder and dispenser engineered for effortless tension control without tangles.','[\"Calibrated dimensional accuracy\", \"Workshop-grade rigid polymer build\", \"Crisp embossed metric markings\", \"Customisable CAD dimensions on request\"]',1080.00,899.00,16.80,140.00,75.00,18.00,95.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',9,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(27,'ORG-AOR-001','accessories-organizer','Accessories Organizer','Organizers & Trays','Architectural EDC valet & accessories tray featuring tailored recesses for timepieces, fountain pens, rings, and wireless earbuds.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',1200.00,999.00,16.80,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',10,1,0,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(28,'ORG-DSK-001','work-tray-gridfinity','Work Tray Gridfinity','Organizers & Trays','Precision Gridfinity-compatible project work tray with integrated fastener wells, driver slots, and magnetic-ready bases.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',1440.00,1199.00,16.70,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',12,1,0,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(29,'ORG-DSK-002','basic-desk-organizer','Basic Desk Organizer','Organizers & Trays','Minimalist tiered desk organizer tailored for stationery, note pads, and daily studio essentials with clean architectural proportions.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',960.00,799.00,16.80,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',15,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(30,'ORG-GRD-001','custom-gridfinity-organizer','Custom Gridfinity Organizer','Organizers & Trays','Custom-configured Gridfinity modular drawer & desktop organizer suite—built to your exact grid dimensions and tool layout.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',1680.00,1399.00,16.70,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',10,1,1,1,1,'2026-12-13 13:50:59','2026-12-15 00:18:45'),
(31,'ORG-TRB-001','tray-box','Tray Box','Organizers & Trays','Precision-fit compartmentalized tray box with crisp interlocking walls for electronics components, jewelry, or stationery.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',1080.00,899.00,16.80,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',14,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(32,'ORG-TRT-001','bow-trinket-tray','Bow Trinket Tray','Organizers & Trays','Sculpted coquette ribbon-bow vanity trinket dish crafted with velvety matte walls for rings, bracelets, and heirloom keepsakes.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',720.00,599.00,16.80,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',17,1,1,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(33,'ORG-TRT-002','cherry-blossom-tray','Cherry Blossom Tray','Organizers & Trays','Delicate cherry-blossom petal jewelry catchall tray with smooth organic contours and subtle layered depth.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',780.00,649.00,16.80,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',14,1,1,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(34,'ORG-TRT-003','shell-tray','Shell Tray','Organizers & Trays','Fluted coastal scallop & ammonite-inspired sculpted valet tray—doubles as a refined jewelry dish or artist palette.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',840.00,699.00,16.80,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',13,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(35,'ORG-TRT-004','pearl-tray','Pearl Tray','Organizers & Trays','Coastal clamshell vanity tray accented with a luminous pearl detail, elevating dresser styling and luxury gift hampers.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',900.00,749.00,16.80,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',12,1,0,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(36,'ORG-TRT-005','flower-tray','Flower Tray','Organizers & Trays','Minimalist five-petal botanical jewelry tray with gently raised rim to keep keys, watches, and delicate rings secure.','[\"Modular desk & vanity architecture\", \"Smooth bevelled interior compartments\", \"Sturdy weighted base geometry\", \"Precision-calibrated fit tolerances\"]',720.00,599.00,16.80,180.00,130.00,55.00,210.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',18,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(37,'RDS-BMK-001','floral-bookmark','Floral Bookmark','Reading & Stationery','Feather-thin botanical cutout bookmark printed with delicate floral filigree that glides cleanly between pages without creasing.','[\"Feather-thin page-friendly profile\", \"Flex-resilient PETG & PLA blends\", \"Clean botanical & architectural cuts\", \"Ideal gift for avid readers\"]',309.00,249.00,19.40,145.00,45.00,4.00,24.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',24,1,1,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(38,'RDS-BMK-002','simons-cat-bookmark','Simons Cat Bookmark','Reading & Stationery','Playful sculpted dangling-cat page marker that perches atop your hardcover or paperback spine.','[\"Feather-thin page-friendly profile\", \"Flex-resilient PETG & PLA blends\", \"Clean botanical & architectural cuts\", \"Ideal gift for avid readers\"]',339.00,279.00,17.70,145.00,45.00,4.00,24.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',20,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(39,'RDS-BMS-001','journal-stencil-bookmark','Journal Stencil Bookmark','Reading & Stationery','Set of 3 architectural bullet-journal stencil bookmarks—combines clean tracker templates, banners, and page marking in one slim profile.','[\"Feather-thin page-friendly profile\", \"Flex-resilient PETG & PLA blends\", \"Clean botanical & architectural cuts\", \"Ideal gift for avid readers\"]',480.00,399.00,16.90,145.00,45.00,4.00,24.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',18,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(40,'RDS-BST-001','book-stand','Book Stand','Reading & Stationery','Foldable ergonomic book & tablet reading easel engineered with multi-angle ratcheted support and flat-pack portability.','[\"Feather-thin page-friendly profile\", \"Flex-resilient PETG & PLA blends\", \"Clean botanical & architectural cuts\", \"Ideal gift for avid readers\"]',960.00,799.00,16.80,145.00,45.00,4.00,24.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',11,1,0,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(41,'TPC-CFC-001','cpu-fan-cover','CPU Fan Cover','Tech & PC Accessories','120mm precision PC fan grille cover available in Lotus, Lightning, and Aorus-inspired geometric weaves—engineered for unobstructed airflow and custom rig aesthetics.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',660.00,549.00,16.80,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',16,1,1,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(42,'TPC-GPU-001','amd-nvidia-gpu-support','AMD Nvidia GPU Support','Tech & PC Accessories','Telescopic anti-sag GPU support pillar with crisp embossed NVIDIA / Radeon badge accents for clean, level graphics card alignment.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',720.00,599.00,16.80,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',15,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(43,'TPC-GPU-002','atlas-gpu-support','Atlas GPU Support','Tech & PC Accessories','Sculptural Atlas Titan statue GPU anti-sag bracket—museum-grade anatomical detail supporting flagship graphics cards with timeless classical drama.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',1200.00,999.00,16.80,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',9,1,1,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(44,'TPC-GPU-003','greek-pillar-gpu-support','Greek Pillar GPU Support','Tech & PC Accessories','Adjustable fluted Greek Doric column GPU support stand with precision threaded height collar for minimalist white or gold PC builds.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',900.00,749.00,16.80,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',12,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(45,'TPC-IEM-001','customized-iem-case','Customized IEM Case','Tech & PC Accessories','Armored pocket vault tailored for audiophile IEM earphones & DAC dongles—features rugged rib armor, custom monogram plate, and snap-lock hinge.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',840.00,699.00,16.80,120.00,95.00,65.00,145.00,1,1,'{\"colour\": true, \"name\": true, \"custom_size_request\": true}',14,1,0,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(46,'TPC-IOS-001','customized-io-shield','Customized IO Shield','Tech & PC Accessories','Custom-measured motherboard rear I/O shield plate for legacy, workstation, or bespoke PC builds missing original factory shields.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',540.00,449.00,16.90,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',10,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(47,'TPC-KBR-001','pebble-keys-2-k380s-riser','Pebble Keys 2 K380s Riser','Tech & PC Accessories','Ergonomic elevation riser sculpted specifically for Logitech Pebble Keys 2 / K380s—delivers optimal typing angle and zero wobble.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',600.00,499.00,16.80,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',13,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(48,'TPC-PHC-001','iphone-case','iPhone Case','Tech & PC Accessories','Precision-vented architectural iPhone case combining shock-absorbing geometry with open thermal airflow channels.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',720.00,599.00,16.80,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',20,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(49,'TPC-PHS-001','phone-stand','Phone Stand','Tech & PC Accessories','Sculpted geometric desktop smartphone cradle with concealed MagSafe/USB-C routing channel and dual portrait/landscape stability.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',540.00,449.00,16.90,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',22,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(50,'TPC-TBS-001','geared-tablet-stand','Geared Tablet Stand','Tech & PC Accessories','Mechanical planetary-geared tablet & phone stand with integrated storage drawer—smooth precision tilt mechanism engineered right off the print bed.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',1320.00,1099.00,16.70,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',8,1,1,1,1,'2026-12-13 13:50:59','2026-12-14 07:28:36'),
(51,'TPC-TBS-002','adjustable-tablet-stand','Adjustable Tablet Stand','Tech & PC Accessories','Heavy-duty multi-notch adjustable iPad and tablet easel built for digital artists, desk setups, and kitchen counters.','[\"Heat-tolerant PETG & reinforced PLA+\", \"Engineered structural rigidity\", \"Clean cable & airflow clearances\", \"Tailored for modern desk & PC setups\"]',1020.00,849.00,16.80,120.00,95.00,65.00,145.00,1,0,'{\"colour\": true, \"name\": false, \"custom_size_request\": true}',12,1,0,0,1,'2026-12-13 13:50:59','2026-12-14 07:28:36');
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `website_settings`
--

DROP TABLE IF EXISTS `website_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `website_settings` (
  `setting_key` varchar(80) NOT NULL,
  `setting_value` text NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `website_settings`
--

LOCK TABLES `website_settings` WRITE;
/*!40000 ALTER TABLE `website_settings` DISABLE KEYS */;
INSERT INTO `website_settings` VALUES
('address_line1','SHREE RENGA NIWAS, AZAD NAGAR,','2026-12-13 13:50:59'),
('address_line2','OPP ROYAL PALACE HALL, MIRZA MANZIL,','2026-12-13 13:50:59'),
('address_line3','PAILIPADA, Trombay,','2026-12-13 13:50:59'),
('address_line4','Mumbai, Maharashtra, 400088','2026-12-13 13:50:59'),
('bank_ac','4113315471','2026-12-13 13:50:59'),
('bank_branch','MUMBAI - MANKHURD','2026-12-13 13:50:59'),
('bank_ifsc','CBIN0282523','2026-12-13 13:50:59'),
('bank_name','Central Bank of India','2026-12-13 13:50:59'),
('brand_name','Shadowz Print','2026-12-13 13:50:59'),
('default_gst_percent','18','2026-12-13 13:50:59'),
('email','shadowzprints@gmail.com','2026-12-14 07:14:25'),
('google_place_id','','2026-12-14 06:38:37'),
('google_places_api_key','','2026-12-14 06:38:37'),
('google_review_url','https://g.page/r/CSjnzWfzowZXEBM/review','2026-12-14 07:59:55'),
('gstin','27BTNPG1882K1Z7','2026-12-13 13:50:59'),
('next_invoice_seq','106','2026-12-25 18:46:50'),
('phone','+91 81080 92224','2026-12-13 14:20:51'),
('require_phone_otp','0','2026-12-13 14:33:47'),
('sms_api_key','','2026-12-13 14:29:29'),
('sms_provider','none','2026-12-13 14:29:29'),
('sms_sender_id','','2026-12-13 14:29:29'),
('sms_webhook_url','','2026-12-13 14:29:29'),
('smtp_from_email','noreply@shadowzprint.in','2026-12-13 13:50:59'),
('smtp_from_name','Shadowz Print','2026-12-13 13:50:59'),
('smtp_host','smtp.gmail.com','2026-12-13 13:50:59'),
('smtp_password','bjwhweymxdvwxxxa','2026-12-13 16:00:02'),
('smtp_port','587','2026-12-13 13:50:59'),
('smtp_user','shadowzprints@gmail.com','2026-12-13 16:00:02'),
('social_facebook','https://facebook.com/shadowzprint','2026-12-13 13:50:59'),
('social_google_maps','https://maps.app.goo.gl/m4tQCFfXiVGH132S8','2026-12-14 07:13:03'),
('social_instagram','https://instagram.com/shadowzprint','2026-12-13 13:50:59'),
('social_linkedin','https://www.linkedin.com/company/shadowzprint','2026-12-14 07:17:43'),
('social_reddit','https://reddit.com/user/shadowzprint','2026-12-13 13:50:59'),
('social_x','https://x.com/shadowzprint','2026-12-13 13:50:59'),
('social_youtube','https://youtube.com/@shadowzprint','2026-12-13 13:50:59'),
('tagline','AFFORDABLE. PRECISION. QUALITY.','2026-12-13 13:50:59'),
('upi_id','202607prtxdlulxcxinpstqrsbrp@cbin','2026-12-13 13:50:59'),
('upi_name','Shadowz Print','2026-12-13 13:50:59'),
('website','https://shadowzprint.in','2026-12-13 13:50:59'),
('whatsapp','918108092224','2026-12-13 14:20:51');
/*!40000 ALTER TABLE `website_settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `wishlists`
--

DROP TABLE IF EXISTS `wishlists`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `wishlists` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `customer_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_wishlist_cust_prod` (`customer_id`,`product_id`),
  KEY `fk_wish_product` (`product_id`),
  CONSTRAINT `fk_wish_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_wish_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `wishlists`
--

LOCK TABLES `wishlists` WRITE;
/*!40000 ALTER TABLE `wishlists` DISABLE KEYS */;
INSERT INTO `wishlists` VALUES
(5,2,43,'2026-12-15 00:38:48');
/*!40000 ALTER TABLE `wishlists` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'shadowz_print'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-12-25 18:55:33
