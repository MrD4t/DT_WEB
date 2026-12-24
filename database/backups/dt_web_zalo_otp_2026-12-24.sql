-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: localhost    Database: dt_web_zalo_otp
-- ------------------------------------------------------
-- Server version	8.4.13-0ubuntu0.26.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `dt_web_zalo_otp`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `dt_web_zalo_otp` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `dt_web_zalo_otp`;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'2026_12_23_000001_create_zalo_bot_otp_tables',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `zalo_chats`
--

DROP TABLE IF EXISTS `zalo_chats`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `zalo_chats` (
  `chat_id` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `zalo_user_id` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_name` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `chat_type` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `first_seen_at` bigint unsigned NOT NULL,
  `last_seen_at` bigint unsigned NOT NULL,
  PRIMARY KEY (`chat_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `zalo_chats`
--

LOCK TABLES `zalo_chats` WRITE;
/*!40000 ALTER TABLE `zalo_chats` DISABLE KEYS */;
/*!40000 ALTER TABLE `zalo_chats` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `zalo_otp_challenges`
--

DROP TABLE IF EXISTS `zalo_otp_challenges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `zalo_otp_challenges` (
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `otp_hmac` char(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `chat_id` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` bigint unsigned NOT NULL,
  `expires_at` bigint unsigned NOT NULL,
  `attempts` tinyint unsigned NOT NULL DEFAULT '0',
  `verified_at` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `zalo_otp_challenges`
--

LOCK TABLES `zalo_otp_challenges` WRITE;
/*!40000 ALTER TABLE `zalo_otp_challenges` DISABLE KEYS */;
INSERT INTO `zalo_otp_challenges` VALUES ('0336700795','10dc1cc43e54a5ed4f56d9ee1679408cdf76a07408faac1da0eb6b0316ec9ac1','9aa867b7aefe47a01eef',1798076871,1798077171,0,NULL),('0336700796','c6383bc62192d3a052e7c8cf57a573b977f01ab6d7f0fb0ea0ccf81641182983','9aa867b7aefe47a01eef',1798080291,1798080591,1,1798080298),('0397996284','38501a74497cbf9d262f30c515e7068cc87e4f5fb2ae3521fe2c89d4297d6d3f','9aa867b7aefe47a01eef',1798074414,1798074714,0,NULL),('0397996285','7c2b15c4b7df6109df5c8962f59f84842d84ba0ff418c46ba2613e0dfd25569c','9aa867b7aefe47a01eef',1798074432,1798074732,0,NULL),('0908111222','6c0196df4f8e98e0de5627793d46266cb8794fba1c77a93db5da4342b766a2d1','9aa867b7aefe47a01eef',1798078480,1798078780,0,NULL),('0908111223','f234c1ed02abe1547ca0ffa7fce99fbd52e844cc777928ec93eeac9f3d145b3f','9aa867b7aefe47a01eef',1798078494,1798078794,1,1798078495),('0987456321','f4152c6a80f81636e2d7c36e468105bb49c749de766e15861a1866daa6c21a8c','9aa867b7aefe47a01eef',1798076901,1798077201,0,NULL);
/*!40000 ALTER TABLE `zalo_otp_challenges` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `zalo_otp_send_logs`
--

DROP TABLE IF EXISTS `zalo_otp_send_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `zalo_otp_send_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sent_at` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_zalo_otp_send_logs_phone_sent` (`phone`,`sent_at`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `zalo_otp_send_logs`
--

LOCK TABLES `zalo_otp_send_logs` WRITE;
/*!40000 ALTER TABLE `zalo_otp_send_logs` DISABLE KEYS */;
INSERT INTO `zalo_otp_send_logs` VALUES (10,'0336700795',1798075354),(11,'0336700795',1798075505),(12,'0336700795',1798075931),(13,'0336700795',1798076180),(14,'0336700795',1798076594),(15,'0336700795',1798076871),(6,'0336700796',1798072965),(7,'0336700796',1798072999),(19,'0336700796',1798080291),(1,'0397996284',1798039310),(2,'0397996284',1798039569),(3,'0397996284',1798072398),(4,'0397996284',1798072637),(5,'0397996284',1798072927),(8,'0397996284',1798074414),(9,'0397996285',1798074432),(17,'0908111222',1798078480),(18,'0908111223',1798078494),(16,'0987456321',1798076901);
/*!40000 ALTER TABLE `zalo_otp_send_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `zalo_phone_links`
--

DROP TABLE IF EXISTS `zalo_phone_links`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `zalo_phone_links` (
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `chat_id` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `zalo_user_id` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `display_name` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `chat_type` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `note` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `linked_at` bigint unsigned NOT NULL,
  `updated_at` bigint unsigned NOT NULL,
  PRIMARY KEY (`phone`),
  KEY `zalo_phone_links_chat_id_index` (`chat_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `zalo_phone_links`
--

LOCK TABLES `zalo_phone_links` WRITE;
/*!40000 ALTER TABLE `zalo_phone_links` DISABLE KEYS */;
/*!40000 ALTER TABLE `zalo_phone_links` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `zalo_processed_messages`
--

DROP TABLE IF EXISTS `zalo_processed_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `zalo_processed_messages` (
  `message_id` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `processed_at` bigint unsigned NOT NULL,
  PRIMARY KEY (`message_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `zalo_processed_messages`
--

LOCK TABLES `zalo_processed_messages` WRITE;
/*!40000 ALTER TABLE `zalo_processed_messages` DISABLE KEYS */;
/*!40000 ALTER TABLE `zalo_processed_messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'dt_web_zalo_otp'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-24 10:10:02
