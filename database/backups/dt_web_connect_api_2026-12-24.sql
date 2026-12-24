-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: localhost    Database: dt_web_connect_api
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
-- Current Database: `dt_web_connect_api`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `dt_web_connect_api` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `dt_web_connect_api`;

--
-- Table structure for table `anh_quy_cach`
--

DROP TABLE IF EXISTS `anh_quy_cach`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `anh_quy_cach` (
  `ma_anh` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ma_quy_cach` bigint unsigned NOT NULL,
  `duong_dan_anh` text COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `thu_tu` int unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`ma_anh`),
  KEY `idx_anh_quy_cach_thu_tu` (`ma_quy_cach`,`thu_tu`),
  CONSTRAINT `anh_quy_cach_ibfk_1` FOREIGN KEY (`ma_quy_cach`) REFERENCES `quy_cach` (`ma_quy_cach`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=208 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `anh_quy_cach`
--

LOCK TABLES `anh_quy_cach` WRITE;
/*!40000 ALTER TABLE `anh_quy_cach` DISABLE KEYS */;
INSERT INTO `anh_quy_cach` VALUES (1,1,'images/products/kn-ydp70/01.webp',0),(2,1,'images/products/drive-catalog/khanest-to-yen-chung-duong-phen-hu-le/5-Euxd6p0n.webp',1),(3,1,'images/products/drive-catalog/khanest-to-yen-chung-duong-phen-hu-le/dsc09594-L9eua6AF.webp',2),(4,1,'images/products/drive-catalog/khanest-to-yen-chung-duong-phen-hu-le/dsc09593-Fp_zQ264.webp',3),(5,1,'images/products/drive-catalog/khanest-to-yen-chung-duong-phen-hu-le/dsc09595-jtN5MbVz.webp',4),(6,2,'images/products/drive-catalog/khanest-to-yen-chung-duong-phen-loc/dsc01677-cPfCENvF.webp',0),(7,2,'images/products/drive-catalog/khanest-to-yen-chung-duong-phen-loc/dsc01679-VWFvlrLo.webp',1),(8,3,'images/products/kn-ydp70hq/01.webp',0),(9,3,'images/products/drive-catalog/khanest-to-yen-chung-duong-phen-hop-qua/dsc01674-ea0rzQyW.webp',1),(10,4,'images/products/kn-ykt70/01.webp',0),(11,4,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-taurin-lysine-hu-le/dsc09624-Ix73Atn1.webp',1),(12,4,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-taurin-lysine-hu-le/dsc09625-ZM8qk8Qw.webp',2),(13,4,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-taurin-lysine-hu-le/dsc09623-Fjjw301A.webp',3),(14,4,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-taurin-lysine-hu-le/dsc01648-bWmAekIp.webp',4),(15,5,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-taurin-lysine-loc/dsc09627-gNbYO15j.webp',0),(16,5,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-taurin-lysine-loc/dsc09629-J2k2dHb1.webp',1),(17,5,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-taurin-lysine-loc/dsc09631-aEe5lEA2.webp',2),(18,6,'images/products/kn-ykc70/01.webp',0),(19,6,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-canxi-hu-le/dsc09634-uX96JDpG.webp',1),(20,6,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-canxi-hu-le/dsc09633-5tnjHSAu.webp',2),(21,6,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-canxi-hu-le/dsc01655-EB5Gjt4o.webp',3),(22,6,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-canxi-hu-le/dsc09635-05SvKYlA.webp',4),(23,6,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-canxi-hu-le/dsc09636-gE3tYxMN.webp',5),(24,7,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-canxi-loc/dsc09642-vUIMswbS.webp',0),(25,7,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-canxi-loc/dsc09640-YmKmwfT1.webp',1),(26,7,'images/products/drive-catalog/tpbs-khanest-to-yen-chung-danh-cho-tre-em-canxi-loc/dsc09638-Cs1kp0iD.webp',2),(27,8,'images/products/dt-ydp70/01.webp',0),(28,8,'images/products/dt-ydp70/02.webp',1),(29,8,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-hu-le/dsc08847-nch5ydDy.webp',2),(30,8,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-hu-le/dsc08844-QfW-pLc3.webp',3),(31,8,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-hu-le/dsc08841-FeD0Y280.webp',4),(32,9,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-khay/dsc01660-Oo3Owm62.webp',0),(33,9,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-khay/dsc01657-Q0x7ptqv.webp',1),(34,9,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-khay/dsc01658-cUX6djzl.webp',2),(35,10,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-loc/dsc08828-_btOaufQ.webp',0),(36,10,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-loc/dsc08829-0xzVg59c.webp',1),(37,10,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-loc/dsc08827-G4KSpuq4.webp',2),(38,11,'images/products/dt-ydp70hq/01.webp',0),(39,11,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-hop-qua/dsc08837-QL7pdgMo.webp',1),(40,11,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-hop-qua/dsc08838-xojZIpcR.webp',2),(41,11,'images/products/drive-catalog/dtnest-to-yen-chung-duong-phen-hop-qua/dsc08839-3XZv4_y9.webp',3),(42,12,'images/products/dt-yk70/01.webp',0),(43,12,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-hu-le/dsc01616-OwT2BXUk.webp',1),(44,12,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-hu-le/dsc01624-bMyycCaa.webp',2),(45,12,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-hu-le/dsc09589-e21GQeUN.webp',3),(46,12,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-hu-le/dsc01626-aFs6F9aX.webp',4),(47,13,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-khay/dsc01633-0QrKyjQC.webp',0),(48,13,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-khay/dsc01634-ObjmIfh0.webp',1),(49,13,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-khay/dsc01632-nW7yc91e.webp',2),(50,14,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-loc/dsc09621-0nn8IUNB.webp',0),(51,14,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-loc/dsc01630-qrJZ0f3O.webp',1),(52,14,'images/products/drive-catalog/tpbs-dtnest-to-yen-chung-danh-cho-tre-em-loc/dsc01629-E8xXqf-5.webp',2),(53,15,'images/products/dt-ykd70/01.webp',0),(54,15,'images/products/dt-ykd70/02.webp',1),(55,15,'images/products/drive-catalog/dtnest-to-yen-chung-khong-duong-hu-le/dsc07805-pAO7gu4E.webp',2),(56,15,'images/products/drive-catalog/dtnest-to-yen-chung-khong-duong-hu-le/dsc07806-fW3D877j.webp',3),(57,15,'images/products/drive-catalog/dtnest-to-yen-chung-khong-duong-hu-le/dsc07807-xSCxda0v.webp',4),(58,16,'images/products/dt-ykd70hq/01.webp',0),(59,16,'images/products/drive-catalog/dtnest-to-yen-chung-khong-duong-hop-qua/dsc07809-VNiD_o1c.webp',1),(60,16,'images/products/drive-catalog/dtnest-to-yen-chung-khong-duong-hop-qua/dsc07815-N-QyKz2B.webp',2),(61,16,'images/products/drive-catalog/dtnest-to-yen-chung-khong-duong-hop-qua/dsc07812-4uh7Kx-f.webp',3),(62,17,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hu-le/dsc07802-uXmGoZds.webp',0),(63,17,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hu-le/dsc07799-VT4IyR6O.webp',1),(64,17,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hu-le/dsc07798-cemHr0YF.webp',2),(65,17,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hu-le/dsc07800-cfCo4VID.webp',3),(66,17,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hu-le/dsc07801-Py2jGS_L.webp',4),(67,18,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-loc/dsc08858-53ncmzR5.webp',0),(68,18,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-loc/dsc08860-Zc9X9wso.webp',1),(69,18,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-loc/dsc08859-xZuUlyge.webp',2),(70,19,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hop-qua/dsc07794-RCJi0djB.webp',0),(71,19,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hop-qua/dsc07795-tQbxDJPz.webp',1),(72,19,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hop-qua/dsc07793-Fw7roG8C.webp',2),(73,19,'images/products/drive-catalog/dtnest-to-yen-chung-tu-vi-hop-qua/dsc07796-2rtsZT4v.webp',3),(74,20,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hu-le/dsc08040-BD0SeUQJ.webp',0),(75,20,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hu-le/dsc08042-rH3qZqZb.webp',1),(76,20,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hu-le/dsc08044-wX2quK-b.webp',2),(77,20,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hu-le/dsc08041-tVIPjqU_.webp',3),(78,20,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hu-le/dsc08043-MlZK1eVZ.webp',4),(79,21,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-loc/dsc08862-zMGO7SOq.webp',0),(80,21,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-loc/dsc08863-sL6Ar5OF.webp',1),(81,21,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-loc/dsc08861-5QXqAvM2.webp',2),(82,22,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hop-qua/dsc08035-ZX6vAEg5.webp',0),(83,22,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hop-qua/dsc08037-31UUiVqH.webp',1),(84,22,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hop-qua/dsc08034-w9eOys71.webp',2),(85,22,'images/products/drive-catalog/dtnest-to-yen-chung-dong-trung-ha-thao-hop-qua/dsc08036-2II4xuu9.webp',3),(86,23,'images/products/dt-stk70/01.webp',0),(87,23,'images/products/drive-catalog/tpbs-dtnest-yen-sua-danh-cho-tre-em-hu-le/dsc08849-jGqS1C4j.webp',1),(88,23,'images/products/drive-catalog/tpbs-dtnest-yen-sua-danh-cho-tre-em-hu-le/dsc08850-b1n3RN2I.webp',2),(89,23,'images/products/drive-catalog/tpbs-dtnest-yen-sua-danh-cho-tre-em-hu-le/dsc08854-V8zZ9asC.webp',3),(90,23,'images/products/drive-catalog/tpbs-dtnest-yen-sua-danh-cho-tre-em-hu-le/dsc08851-zB-KjGGG.webp',4),(91,24,'images/products/drive-catalog/tpbs-dtnest-yen-sua-danh-cho-tre-em-khay/dsc08866-8feOImOF.webp',0),(92,24,'images/products/drive-catalog/tpbs-dtnest-yen-sua-danh-cho-tre-em-khay/dsc08864-RdbpqDIj.webp',1),(93,24,'images/products/drive-catalog/tpbs-dtnest-yen-sua-danh-cho-tre-em-khay/dsc08869-5pZTOBbi.webp',2),(98,26,'images/products/dt-rt100/01.webp',0),(99,26,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-tui-zip-100gr/ban-sao-cua-ban-sao-cua-dsc00904-0l4CyU-y.webp',1),(100,26,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-tui-zip-100gr/ban-sao-cua-ban-sao-cua-dsc00905-sZtXA0b5.webp',2),(101,26,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-tui-zip-100gr/ban-sao-cua-ban-sao-cua-dsc00903-sJQisOCU.webp',3),(102,27,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-hop-100gr/dsc08822-Uep4sFX8.webp',0),(103,27,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-hop-100gr/dsc08820-X5QuV4Rv.webp',1),(104,27,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-hop-100gr/dsc08823-VYoaaglI.webp',2),(105,27,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-hop-100gr/dsc08825-Kfy9CNLs.webp',3),(106,27,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-hop-100gr/dsc08824-uzG_yKja.webp',4),(107,27,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-hop-100gr/dsc08821-ZcGtGbTw.webp',5),(108,28,'images/products/dt-rh240/01.webp',0),(109,28,'images/products/dt-rh240/02.webp',1),(110,28,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-hop-240gr/dsc08812-HhkCNiEx.webp',2),(111,28,'images/products/drive-catalog/rong-nho-tach-nuoc-okinawa-hop-240gr/dsc09612-9wUEWW16.webp',3),(112,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/ban-sao-cua-ban-sao-cua-dsc00900-tlVAY0PS.webp',0),(113,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/ban-sao-cua-ban-sao-cua-dsc00896-O8LSSYEq.webp',1),(114,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/dsc01975-dGOP2ECq.webp',2),(115,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/f57d3bea-0e55-4001-9871-76473fd07bc6-PLNsihyg.webp',3),(116,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/ban-sao-cua-ban-sao-cua-dsc00897--JpqH5ky.webp',4),(117,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/dsc01706-9LNUCbZ3.webp',5),(118,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/ban-sao-cua-ban-sao-cua-dsc00894-JHPNMHtw.webp',6),(119,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/ban-sao-cua-ban-sao-cua-dsc00899-Kfr-8l3e.webp',7),(120,29,'images/products/drive-catalog/okinawa-thach-rong-nho-3-vi/ban-sao-cua-ban-sao-cua-dsc00901-42ATXnQz.webp',8),(121,30,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-rong-nho/dsc07687-bsHMGx6b.webp',0),(122,30,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-rong-nho/dsc07688-X-jAcI6Q.webp',1),(123,30,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-rong-nho/dsc07686-1pj_vaTC.webp',2),(124,30,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-rong-nho/dsc07728-bzutVsWD.webp',3),(125,30,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-rong-nho/dsc07680-etnvyp3B.webp',4),(126,31,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-ngu-vi/dsc07727-hffmovmk.webp',0),(127,31,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-ngu-vi/dsc07722-Y2mwHkxs.webp',1),(128,31,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-ngu-vi/dsc07692-YWjT-o5k.webp',2),(129,31,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-ngu-vi/dsc07691-JBbdg6XR.webp',3),(130,31,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-ngu-vi/dsc07682-uZu3gBem.webp',4),(131,31,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-ngu-vi/dsc07681-qU18f14b.webp',5),(132,31,'images/products/drive-catalog/dtnest-che-to-yen-dtnest-che-to-yen-ngu-vi/dsc07689-_AIHSV0O.webp',6),(133,32,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-2-chen/dsc07965-EXr3SWuU.webp',0),(134,32,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-2-chen/dsc07971-KaF3yeiS.webp',1),(135,32,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-2-chen/dsc07974--K2eCc1k.webp',2),(136,32,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-2-chen/dsc07979-0FPUb9FY.webp',3),(137,32,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-2-chen/dsc07980-OuO4ayL5.webp',4),(138,33,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-cao-cap-4-chen/dsc07720-vaeWbm9C.webp',0),(139,33,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-cao-cap-4-chen/dsc07713-laik2AcB.webp',1),(140,33,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-cao-cap-4-chen/dsc07717-ydE5g_js.webp',2),(141,33,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-cao-cap-4-chen/dsc07702-_9lMO6yy.webp',3),(142,34,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-premium-4-chen/z6993963776973-e2d8ff915cf51c855f76c-7z8-BLyr.webp',0),(143,34,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-premium-4-chen/z6993961503487-9376954104e711d33d21a-D8yn6ptF.webp',1),(144,34,'images/products/drive-catalog/dtnest-che-to-yen-hop-qua-che-yen-premium-4-chen/z6993966973814-492f4ab00e9a41d28656f-q5N-y2-V.webp',2),(145,35,'images/products/drive-catalog/okinawa-thach-mem-rong-nho-4-vi/ban-sao-cua-ban-sao-cua-dsc01985-SVBJ959g.webp',0),(146,35,'images/products/drive-catalog/okinawa-thach-mem-rong-nho-4-vi/ban-sao-cua-ban-sao-cua-dsc00069-1La0vUZD.webp',1),(147,35,'images/products/drive-catalog/okinawa-thach-mem-rong-nho-4-vi/ban-sao-cua-ban-sao-cua-dsc00070-LAZ09K2b.webp',2),(148,35,'images/products/drive-catalog/okinawa-thach-mem-rong-nho-4-vi/ban-sao-cua-ban-sao-cua-dsc01995-o_IxNtTY.webp',3),(149,35,'images/products/drive-catalog/okinawa-thach-mem-rong-nho-4-vi/ban-sao-cua-ban-sao-cua-dsc01990-ABh4Hbr4.webp',4),(177,36,'images/products/dt-yk70hq/dtnest-tre-em-loc.webp',0),(178,36,'images/products/dt-yk70hq/dtnest-tre-em-loc-2.webp',1),(179,36,'images/products/dt-yk70hq/dtnest-tre-em-loc-3.webp',2),(180,37,'images/products/ttrn500/okinawa-thach-3vi.webp',0),(181,37,'images/products/ttrn500/okinawa-thach-3vi-2.webp',1),(182,37,'images/products/ttrn500/okinawa-thach-3vi-3.webp',2),(183,37,'images/products/ttrn500/okinawa-thach-3vi-4.webp',3),(184,37,'images/products/ttrn500/okinawa-thach-3vi-5.webp',4),(185,37,'images/products/ttrn500/okinawa-thach-3vi-6.webp',5),(186,37,'images/products/ttrn500/okinawa-thach-3vi-7.webp',6),(187,37,'images/products/ttrn500/okinawa-thach-3vi-8.webp',7),(188,38,'images/products/ttrn1000/okinawa-thach-4vi.webp',0),(189,38,'images/products/ttrn1000/okinawa-thach-4vi-2.webp',1),(190,38,'images/products/ttrn1000/okinawa-thach-4vi-3.webp',2),(191,38,'images/products/ttrn1000/okinawa-thach-4vi-4.webp',3),(192,38,'images/products/ttrn1000/okinawa-thach-4vi-5.webp',4),(193,39,'images/products/bjvd/okinawa-thach-4vi.webp',0),(194,40,'images/products/bjvdl/okinawa-thach-3vi.webp',0),(195,41,'images/products/bjvx/okinawa-thach-4vi.webp',0),(196,42,'images/products/bjvv/okinawa-thach-3vi.webp',0),(197,43,'images/products/bjvvq/okinawa-thach-4vi.webp',0),(198,44,'images/products/ks-rn100/khasea-rong-nho.webp',0),(199,44,'images/products/ks-rn100/khasea-rong-nho-2.webp',1),(200,44,'images/products/ks-rn100/khasea-rong-nho-3.webp',2),(201,44,'images/products/ks-rn100/khasea-rong-nho-4.webp',3),(202,44,'images/products/ks-rn100/khasea-rong-nho-5.webp',4),(203,44,'images/products/ks-rn100/khasea-rong-nho-6.webp',5),(204,25,'images/products/dt-yt800/dtnest-yen-tho-800g.webp',0),(205,25,'images/products/dt-yt800/dtnest-yen-tho-800g-2.webp',1),(206,25,'images/products/dt-yt800/dtnest-yen-tho-800g-3.webp',2),(207,25,'images/products/dt-yt800/dtnest-yen-tho-800g-4.webp',3);
/*!40000 ALTER TABLE `anh_quy_cach` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `banner`
--

DROP TABLE IF EXISTS `banner`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `banner` (
  `ma_banner` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tieu_de` varchar(150) COLLATE utf8mb4_unicode_520_ci DEFAULT NULL,
  `duong_dan_anh` text COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `duong_dan_lien_ket` text COLLATE utf8mb4_unicode_520_ci,
  `thu_tu` int unsigned NOT NULL DEFAULT '0',
  `hien_thi` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`ma_banner`),
  CONSTRAINT `banner_chk_1` CHECK ((char_length(trim(`duong_dan_anh`)) > 0)),
  CONSTRAINT `banner_chk_2` CHECK ((`hien_thi` in (0,1)))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `banner`
--

LOCK TABLES `banner` WRITE;
/*!40000 ALTER TABLE `banner` DISABLE KEYS */;
INSERT INTO `banner` VALUES (1,'Yến sào DTNest','images/banner/yen-sao.webp','/?danh_muc=1',0,1),(2,'Yến sào và rong nho','images/banner/rong-nho-va-yen-sao-tinh-khiet.webp','/?scroll=san-pham',1,1),(3,'Rong nho Okinawa','images/banner/rong-nho.webp','/?danh_muc=2',2,1);
/*!40000 ALTER TABLE `banner` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chi_tiet_don_hang`
--

DROP TABLE IF EXISTS `chi_tiet_don_hang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chi_tiet_don_hang` (
  `ma_don_hang` bigint unsigned NOT NULL,
  `ma_quy_cach` bigint unsigned NOT NULL,
  `ten_san_pham_luc_dat` varchar(255) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `ten_quy_cach_luc_dat` varchar(150) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `so_luong` int unsigned NOT NULL,
  `don_gia_luc_dat` bigint unsigned NOT NULL,
  PRIMARY KEY (`ma_don_hang`,`ma_quy_cach`),
  KEY `ma_quy_cach` (`ma_quy_cach`),
  CONSTRAINT `chi_tiet_don_hang_ibfk_1` FOREIGN KEY (`ma_don_hang`) REFERENCES `don_hang` (`ma_don_hang`),
  CONSTRAINT `chi_tiet_don_hang_ibfk_2` FOREIGN KEY (`ma_quy_cach`) REFERENCES `quy_cach` (`ma_quy_cach`),
  CONSTRAINT `chi_tiet_don_hang_chk_1` CHECK ((`so_luong` > 0)),
  CONSTRAINT `chi_tiet_don_hang_chk_2` CHECK ((`don_gia_luc_dat` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chi_tiet_don_hang`
--

LOCK TABLES `chi_tiet_don_hang` WRITE;
/*!40000 ALTER TABLE `chi_tiet_don_hang` DISABLE KEYS */;
INSERT INTO `chi_tiet_don_hang` VALUES (1,2,'KhaNest - Yến chưng đường phèn 70ml','Lốc 6 hũ × 70 ml',1,216000),(1,29,'Okinawa - Thạch thanh rong nho','Hộp 15 cây',2,70000),(2,22,'DTNest - Yến chưng đông trùng hạ thảo 70ml','Hộp quà 6 hũ × 70 ml',1,380000),(2,32,'DTNest - Chè Yến cao cấp','Hộp 2 chén (1 rong nho, 1 ngũ vị)',1,250000),(3,13,'DTNest - Yến chưng dành cho trẻ em 70ml','Khay 6 hũ × 70 ml',1,266000),(3,27,'Okinawa - Rong nho tách nước','Hộp 100 g (5 gói)',2,85000),(4,2,'KhaNest - Yến chưng đường phèn 70ml','Lốc 6 hũ × 70 ml',1,216000),(4,29,'Okinawa - Thạch thanh rong nho','Hộp 15 cây',2,70000),(5,22,'DTNest - Yến chưng đông trùng hạ thảo 70ml','Hộp quà 6 hũ × 70 ml',1,380000),(5,32,'DTNest - Chè Yến cao cấp','Hộp 2 chén (1 rong nho, 1 ngũ vị)',1,250000),(6,13,'DTNest - Yến chưng dành cho trẻ em 70ml','Khay 6 hũ × 70 ml',1,266000),(6,27,'Okinawa - Rong nho tách nước','Hộp 100 g (5 gói)',2,85000),(7,2,'KhaNest - Yến chưng đường phèn 70ml','Lốc 6 hũ × 70 ml',1,216000),(7,29,'Okinawa - Thạch thanh rong nho','Hộp 15 cây',2,70000),(8,22,'DTNest - Yến chưng đông trùng hạ thảo 70ml','Hộp quà 6 hũ × 70 ml',1,380000),(8,32,'DTNest - Chè Yến cao cấp','Hộp 2 chén (1 rong nho, 1 ngũ vị)',1,250000),(9,13,'DTNest - Yến chưng dành cho trẻ em 70ml','Khay 6 hũ × 70 ml',1,266000),(9,27,'Okinawa - Rong nho tách nước','Hộp 100 g (5 gói)',2,85000),(10,2,'KhaNest - Yến chưng đường phèn 70ml','Lốc 6 hũ × 70 ml',1,216000),(10,29,'Okinawa - Thạch thanh rong nho','Hộp 15 cây',2,70000),(11,22,'DTNest - Yến chưng đông trùng hạ thảo 70ml','Hộp quà 6 hũ × 70 ml',1,380000),(11,32,'DTNest - Chè Yến cao cấp','Hộp 2 chén (1 rong nho, 1 ngũ vị)',1,250000),(12,13,'DTNest - Yến chưng dành cho trẻ em 70ml','Khay 6 hũ × 70 ml',1,266000),(12,27,'Okinawa - Rong nho tách nước','Hộp 100 g (5 gói)',2,85000),(13,2,'KhaNest - Yến chưng đường phèn 70ml','Lốc 6 hũ × 70 ml',1,216000),(13,29,'Okinawa - Thạch thanh rong nho','Hộp 15 cây',2,70000),(14,22,'DTNest - Yến chưng đông trùng hạ thảo 70ml','Hộp quà 6 hũ × 70 ml',1,380000),(14,32,'DTNest - Chè Yến cao cấp','Hộp 2 chén (1 rong nho, 1 ngũ vị)',1,250000),(15,13,'DTNest - Yến chưng dành cho trẻ em 70ml','Khay 6 hũ × 70 ml',1,266000),(15,27,'Okinawa - Rong nho tách nước','Hộp 100 g (5 gói)',2,85000),(16,2,'KhaNest - Yến chưng đường phèn 70ml','Lốc 6 hũ × 70 ml',1,216000),(16,29,'Okinawa - Thạch thanh rong nho','Hộp 15 cây',2,70000),(17,22,'DTNest - Yến chưng đông trùng hạ thảo 70ml','Hộp quà 6 hũ × 70 ml',1,380000),(17,32,'DTNest - Chè Yến cao cấp','Hộp 2 chén (1 rong nho, 1 ngũ vị)',1,250000),(18,13,'DTNest - Yến chưng dành cho trẻ em 70ml','Khay 6 hũ × 70 ml',1,266000),(18,27,'Okinawa - Rong nho tách nước','Hộp 100 g (5 gói)',2,85000),(19,2,'KhaNest - Yến chưng đường phèn 70ml','Lốc 6 hũ × 70 ml',1,216000),(19,29,'Okinawa - Thạch thanh rong nho','Hộp 15 cây',2,70000),(20,22,'DTNest - Yến chưng đông trùng hạ thảo 70ml','Hộp quà 6 hũ × 70 ml',1,380000),(20,32,'DTNest - Chè Yến cao cấp','Hộp 2 chén (1 rong nho, 1 ngũ vị)',1,250000),(21,13,'DTNest - Yến chưng dành cho trẻ em 70ml','Khay 6 hũ × 70 ml',1,266000),(21,27,'Okinawa - Rong nho tách nước','Hộp 100 g (5 gói)',2,85000),(22,1,'KhaNest - Yến chưng đường phèn 70ml','Hũ 70 ml',1,37000);
/*!40000 ALTER TABLE `chi_tiet_don_hang` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `danh_gia_san_pham`
--

DROP TABLE IF EXISTS `danh_gia_san_pham`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `danh_gia_san_pham` (
  `ma_danh_gia` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ma_san_pham` bigint unsigned NOT NULL,
  `ma_khach_hang` bigint unsigned NOT NULL,
  `so_sao` tinyint unsigned NOT NULL,
  `binh_luan` text COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `ngay_tao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ma_danh_gia`),
  UNIQUE KEY `ma_san_pham` (`ma_san_pham`,`ma_khach_hang`),
  KEY `ma_khach_hang` (`ma_khach_hang`),
  CONSTRAINT `danh_gia_san_pham_ibfk_1` FOREIGN KEY (`ma_san_pham`) REFERENCES `san_pham` (`ma_san_pham`),
  CONSTRAINT `danh_gia_san_pham_ibfk_2` FOREIGN KEY (`ma_khach_hang`) REFERENCES `khach_hang` (`ma_khach_hang`),
  CONSTRAINT `danh_gia_san_pham_chk_1` CHECK ((`so_sao` between 1 and 5)),
  CONSTRAINT `danh_gia_san_pham_chk_2` CHECK (regexp_like(`binh_luan`,_utf8mb4'[^[:space:]]'))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `danh_gia_san_pham`
--

LOCK TABLES `danh_gia_san_pham` WRITE;
/*!40000 ALTER TABLE `danh_gia_san_pham` DISABLE KEYS */;
INSERT INTO `danh_gia_san_pham` VALUES (1,12,1,1,'[Demo] Hộp bị móp khi nhận.','2026-12-23 21:53:40'),(2,1,2,2,'[Demo] Giao chậm hơn dự kiến.','2026-12-23 21:53:40'),(3,8,3,3,'[Demo] Sản phẩm đúng mô tả.','2026-12-23 21:53:40'),(4,13,4,4,'[Demo] Đóng gói cẩn thận.','2026-12-23 21:53:40'),(5,11,5,5,'[Demo] Đúng quy cách, giao nhanh.','2026-12-23 21:53:40'),(6,5,6,1,'[Demo] Hộp bị móp khi nhận.','2026-12-23 21:53:40'),(7,13,7,2,'[Demo] Giao chậm hơn dự kiến.','2026-12-23 21:53:40'),(8,6,8,3,'[Demo] Sản phẩm đúng mô tả.','2026-12-23 21:53:40'),(9,11,9,4,'[Demo] Đóng gói cẩn thận.','2026-12-23 21:53:40'),(10,7,10,5,'[Demo] Đúng quy cách, giao nhanh.','2026-12-23 21:53:40');
/*!40000 ALTER TABLE `danh_gia_san_pham` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `danh_muc`
--

DROP TABLE IF EXISTS `danh_muc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `danh_muc` (
  `ma_danh_muc` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ten_danh_muc` varchar(150) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `mo_ta` text COLLATE utf8mb4_unicode_520_ci,
  PRIMARY KEY (`ma_danh_muc`),
  UNIQUE KEY `ten_danh_muc` (`ten_danh_muc`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `danh_muc`
--

LOCK TABLES `danh_muc` WRITE;
/*!40000 ALTER TABLE `danh_muc` DISABLE KEYS */;
INSERT INTO `danh_muc` VALUES (1,'Yến sào',NULL),(2,'Rong nho',NULL);
/*!40000 ALTER TABLE `danh_muc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `don_hang`
--

DROP TABLE IF EXISTS `don_hang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `don_hang` (
  `ma_don_hang` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ma_tra_cuu` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `ma_khach_hang` bigint unsigned DEFAULT NULL,
  `ten_nguoi_nhan` varchar(150) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `so_dien_thoai_nhan` varchar(10) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `dia_chi_giao` text COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `ghi_chu` text COLLATE utf8mb4_unicode_520_ci,
  `phi_giao_hang` bigint unsigned NOT NULL DEFAULT '0',
  `trang_thai` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'cho_xac_nhan',
  `thu_cod_luc` datetime DEFAULT NULL,
  `giao_that_bai_luc` datetime DEFAULT NULL,
  `ly_do_giao_that_bai` text COLLATE utf8mb4_unicode_520_ci,
  `hoan_kho_luc` datetime DEFAULT NULL,
  `ngay_dat` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ma_don_hang`),
  UNIQUE KEY `ma_tra_cuu` (`ma_tra_cuu`),
  KEY `idx_don_hang_trang_thai_ngay` (`trang_thai`,`ngay_dat`),
  KEY `ma_khach_hang` (`ma_khach_hang`),
  CONSTRAINT `don_hang_ibfk_1` FOREIGN KEY (`ma_khach_hang`) REFERENCES `khach_hang` (`ma_khach_hang`),
  CONSTRAINT `chk_don_hang_da_hoan_hang` CHECK (((`trang_thai` <> _utf8mb4'da_hoan_hang') or ((`giao_that_bai_luc` is not null) and (`hoan_kho_luc` is not null)))),
  CONSTRAINT `chk_don_hang_giao_that_bai` CHECK (((`trang_thai` <> _utf8mb4'giao_that_bai') or ((`giao_that_bai_luc` is not null) and (`ly_do_giao_that_bai` is not null) and (char_length(trim(`ly_do_giao_that_bai`)) > 0) and (`hoan_kho_luc` is null)))),
  CONSTRAINT `chk_don_hang_hoan_kho` CHECK (((`hoan_kho_luc` is null) or (`trang_thai` in (_utf8mb4'da_hoan_hang',_utf8mb4'da_huy')))),
  CONSTRAINT `chk_don_hang_hoan_tat` CHECK (((`trang_thai` <> _utf8mb4'hoan_tat') or (`thu_cod_luc` is not null))),
  CONSTRAINT `chk_don_hang_trang_thai` CHECK ((`trang_thai` in (_utf8mb4'cho_xac_nhan',_utf8mb4'da_xac_nhan',_utf8mb4'dang_giao',_utf8mb4'hoan_tat',_utf8mb4'giao_that_bai',_utf8mb4'da_hoan_hang',_utf8mb4'da_huy'))),
  CONSTRAINT `don_hang_chk_1` CHECK (((char_length(`so_dien_thoai_nhan`) = 10) and (not(regexp_like(`so_dien_thoai_nhan`,_utf8mb4'[^0-9]')))))
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `don_hang`
--

LOCK TABLES `don_hang` WRITE;
/*!40000 ALTER TABLE `don_hang` DISABLE KEYS */;
INSERT INTO `don_hang` VALUES (1,'DTDEMO001',1,'Khách mẫu 01','0000000001','Địa chỉ thử nghiệm số 1, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'cho_xac_nhan',NULL,NULL,NULL,NULL,'2026-12-22 21:52:40'),(2,'DTDEMO002',2,'Khách mẫu 02','0000000002','Địa chỉ thử nghiệm số 2, Nha Trang','[Demo] Đơn thử nghiệm COD',0,'cho_xac_nhan',NULL,NULL,NULL,NULL,'2026-12-21 21:51:40'),(3,'DTDEMO003',NULL,'Khách vãng lai mẫu 3','0000000003','Địa chỉ thử nghiệm số 3, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'cho_xac_nhan',NULL,NULL,NULL,NULL,'2026-12-20 21:50:40'),(4,'DTDEMO004',4,'Khách mẫu 04','0000000004','Địa chỉ thử nghiệm số 4, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'da_xac_nhan',NULL,NULL,NULL,NULL,'2026-12-19 21:49:40'),(5,'DTDEMO005',5,'Khách mẫu 05','0000000005','Địa chỉ thử nghiệm số 5, Nha Trang','[Demo] Đơn thử nghiệm COD',0,'da_xac_nhan',NULL,NULL,NULL,NULL,'2026-12-18 21:48:40'),(6,'DTDEMO006',NULL,'Khách vãng lai mẫu 6','0000000006','Địa chỉ thử nghiệm số 6, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'da_xac_nhan',NULL,NULL,NULL,NULL,'2026-12-17 21:47:40'),(7,'DTDEMO007',7,'Khách mẫu 07','0000000007','Địa chỉ thử nghiệm số 7, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'dang_giao',NULL,NULL,NULL,NULL,'2026-12-16 21:46:40'),(8,'DTDEMO008',8,'Khách mẫu 08','0000000008','Địa chỉ thử nghiệm số 8, Nha Trang','[Demo] Đơn thử nghiệm COD',0,'dang_giao',NULL,NULL,NULL,NULL,'2026-12-15 21:45:40'),(9,'DTDEMO009',NULL,'Khách vãng lai mẫu 9','0000000009','Địa chỉ thử nghiệm số 9, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'dang_giao',NULL,NULL,NULL,NULL,'2026-12-14 21:44:40'),(10,'DTDEMO010',10,'Khách mẫu 10','0000000010','Địa chỉ thử nghiệm số 10, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'hoan_tat','2026-12-14 05:43:40',NULL,NULL,NULL,'2026-12-13 21:43:40'),(11,'DTDEMO011',1,'Khách mẫu 01','0000000001','Địa chỉ thử nghiệm số 1, Nha Trang','[Demo] Đơn thử nghiệm COD',0,'hoan_tat','2026-12-13 05:42:40',NULL,NULL,NULL,'2026-12-12 21:42:40'),(12,'DTDEMO012',NULL,'Khách vãng lai mẫu 12','0000000002','Địa chỉ thử nghiệm số 2, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'hoan_tat','2026-12-12 05:41:40',NULL,NULL,NULL,'2026-12-11 21:41:40'),(13,'DTDEMO013',3,'Khách mẫu 03','0000000003','Địa chỉ thử nghiệm số 3, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'giao_that_bai',NULL,'2026-12-11 03:40:40','Không liên hệ được người nhận',NULL,'2026-12-10 21:40:40'),(14,'DTDEMO014',4,'Khách mẫu 04','0000000004','Địa chỉ thử nghiệm số 4, Nha Trang','[Demo] Đơn thử nghiệm COD',0,'giao_that_bai',NULL,'2026-12-10 03:39:40','Không liên hệ được người nhận',NULL,'2026-12-09 21:39:40'),(15,'DTDEMO015',NULL,'Khách vãng lai mẫu 15','0000000005','Địa chỉ thử nghiệm số 5, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'giao_that_bai',NULL,'2026-12-09 03:38:40','Không liên hệ được người nhận',NULL,'2026-12-08 21:38:40'),(16,'DTDEMO016',6,'Khách mẫu 06','0000000006','Địa chỉ thử nghiệm số 6, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'da_hoan_hang',NULL,'2026-12-08 03:37:40','Không liên hệ được người nhận','2026-12-08 09:37:40','2026-12-07 21:37:40'),(17,'DTDEMO017',7,'Khách mẫu 07','0000000007','Địa chỉ thử nghiệm số 7, Nha Trang','[Demo] Đơn thử nghiệm COD',0,'da_hoan_hang',NULL,'2026-12-07 03:36:40','Không liên hệ được người nhận','2026-12-07 09:36:40','2026-12-06 21:36:40'),(18,'DTDEMO018',NULL,'Khách vãng lai mẫu 18','0000000008','Địa chỉ thử nghiệm số 8, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'da_hoan_hang',NULL,'2026-12-06 03:35:40','Không liên hệ được người nhận','2026-12-06 09:35:40','2026-12-05 21:35:40'),(19,'DTDEMO019',9,'Khách mẫu 09','0000000009','Địa chỉ thử nghiệm số 9, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'da_huy',NULL,NULL,NULL,NULL,'2026-12-04 21:34:40'),(20,'DTDEMO020',10,'Khách mẫu 10','0000000010','Địa chỉ thử nghiệm số 10, Nha Trang','[Demo] Đơn thử nghiệm COD',0,'da_huy',NULL,NULL,NULL,'2026-12-04 09:33:40','2026-12-03 21:33:40'),(21,'DTDEMO021',NULL,'Khách vãng lai mẫu 21','0000000001','Địa chỉ thử nghiệm số 1, Nha Trang','[Demo] Đơn thử nghiệm COD',30000,'da_huy',NULL,NULL,NULL,'2026-12-03 09:32:40','2026-12-02 21:32:40'),(22,'DT202612243JWLFSGSKS',NULL,'Nguyễn Ngọc Tú','0987654321','1234567890','123456765434567890',30000,'cho_xac_nhan',NULL,NULL,NULL,NULL,'2026-12-24 09:09:25');
/*!40000 ALTER TABLE `don_hang` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `khach_hang`
--

DROP TABLE IF EXISTS `khach_hang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `khach_hang` (
  `ma_khach_hang` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ho_ten` varchar(150) COLLATE utf8mb4_unicode_520_ci DEFAULT NULL,
  `so_dien_thoai` varchar(10) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `xac_minh_so_dien_thoai_luc` datetime DEFAULT NULL,
  `email` varchar(254) COLLATE utf8mb4_unicode_520_ci DEFAULT NULL,
  `dia_chi` text COLLATE utf8mb4_unicode_520_ci,
  PRIMARY KEY (`ma_khach_hang`),
  UNIQUE KEY `so_dien_thoai` (`so_dien_thoai`),
  CONSTRAINT `khach_hang_chk_1` CHECK (((char_length(`so_dien_thoai`) = 10) and (not(regexp_like(`so_dien_thoai`,_utf8mb4'[^0-9]')))))
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `khach_hang`
--

LOCK TABLES `khach_hang` WRITE;
/*!40000 ALTER TABLE `khach_hang` DISABLE KEYS */;
INSERT INTO `khach_hang` VALUES (1,'Khách mẫu 01','0000000001',NULL,'dt-demo-1@example.invalid','Địa chỉ thử nghiệm số 1, Nha Trang'),(2,'Khách mẫu 02','0000000002',NULL,'dt-demo-2@example.invalid','Địa chỉ thử nghiệm số 2, Nha Trang'),(3,'Khách mẫu 03','0000000003',NULL,'dt-demo-3@example.invalid','Địa chỉ thử nghiệm số 3, Nha Trang'),(4,'Khách mẫu 04','0000000004',NULL,'dt-demo-4@example.invalid','Địa chỉ thử nghiệm số 4, Nha Trang'),(5,'Khách mẫu 05','0000000005',NULL,'dt-demo-5@example.invalid','Địa chỉ thử nghiệm số 5, Nha Trang'),(6,'Khách mẫu 06','0000000006',NULL,'dt-demo-6@example.invalid','Địa chỉ thử nghiệm số 6, Nha Trang'),(7,'Khách mẫu 07','0000000007',NULL,'dt-demo-7@example.invalid','Địa chỉ thử nghiệm số 7, Nha Trang'),(8,'Khách mẫu 08','0000000008',NULL,'dt-demo-8@example.invalid','Địa chỉ thử nghiệm số 8, Nha Trang'),(9,'Khách mẫu 09','0000000009',NULL,'dt-demo-9@example.invalid','Địa chỉ thử nghiệm số 9, Nha Trang'),(10,'Khách mẫu 10','0000000010',NULL,'dt-demo-10@example.invalid','Địa chỉ thử nghiệm số 10, Nha Trang'),(11,'Khách hàng 6284','0397996284','2026-12-24 07:42:14',NULL,NULL),(12,'Khách hàng 0795','0336700795','2026-12-24 08:43:18',NULL,NULL),(13,'Khách hàng 1223','0908111223','2026-12-24 09:14:55',NULL,NULL),(14,'Khách hàng 0796','0336700796','2026-12-24 09:44:58',NULL,NULL);
/*!40000 ALTER TABLE `khach_hang` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `khuyen_mai`
--

DROP TABLE IF EXISTS `khuyen_mai`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `khuyen_mai` (
  `ma_khuyen_mai` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ten_khuyen_mai` varchar(255) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `phan_tram_giam` tinyint unsigned NOT NULL,
  `ngay_bat_dau` date NOT NULL,
  `ngay_ket_thuc` date NOT NULL,
  PRIMARY KEY (`ma_khuyen_mai`),
  CONSTRAINT `khuyen_mai_chk_1` CHECK ((char_length(trim(`ten_khuyen_mai`)) > 0)),
  CONSTRAINT `khuyen_mai_chk_2` CHECK ((`phan_tram_giam` between 1 and 99)),
  CONSTRAINT `khuyen_mai_chk_3` CHECK ((`ngay_bat_dau` <= `ngay_ket_thuc`))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `khuyen_mai`
--

LOCK TABLES `khuyen_mai` WRITE;
/*!40000 ALTER TABLE `khuyen_mai` DISABLE KEYS */;
INSERT INTO `khuyen_mai` VALUES (1,'[Demo] Yến tứ vị',10,'2026-12-22','2027-01-06'),(2,'[Demo] Thạch rong nho',15,'2027-01-07','2027-01-22'),(3,'[Demo] Yến đông trùng',5,'2026-10-24','2026-11-08');
/*!40000 ALTER TABLE `khuyen_mai` ENABLE KEYS */;
UNLOCK TABLES;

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
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'2026_12_15_000001_create_dt_web_tables',1),(2,'2026_12_16_000001_apply_promotions_to_variants',1),(3,'2026_12_18_000001_retire_product_promotions',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `quan_tri_vien`
--

DROP TABLE IF EXISTS `quan_tri_vien`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quan_tri_vien` (
  `ma_quan_tri_vien` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ten_dang_nhap` varchar(100) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `mat_khau_bam` varchar(255) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `dang_hoat_dong` tinyint NOT NULL DEFAULT '1',
  `ngay_tao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ma_quan_tri_vien`),
  UNIQUE KEY `ten_dang_nhap` (`ten_dang_nhap`),
  CONSTRAINT `quan_tri_vien_chk_1` CHECK (((char_length(trim(`ten_dang_nhap`)) > 0) and (`ten_dang_nhap` = trim(`ten_dang_nhap`)))),
  CONSTRAINT `quan_tri_vien_chk_2` CHECK ((char_length(trim(`mat_khau_bam`)) > 0)),
  CONSTRAINT `quan_tri_vien_chk_3` CHECK ((`dang_hoat_dong` in (0,1)))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `quan_tri_vien`
--

LOCK TABLES `quan_tri_vien` WRITE;
/*!40000 ALTER TABLE `quan_tri_vien` DISABLE KEYS */;
INSERT INTO `quan_tri_vien` VALUES (1,'admin','$2y$12$HFA/.KMHLgBeiLDn3ybx0u0ov.fTZe72ZyGo5AAAQsrKv231.vfRm',1,'2026-12-23 21:53:40'),(2,'demo_nhanvien','$2y$12$dVc/m3PMdZJXW1vm2KE2s.5VFCRNUakh5JqPW9RGVPwzZvffS80P6',1,'2026-12-23 21:53:40');
/*!40000 ALTER TABLE `quan_tri_vien` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `quy_cach`
--

DROP TABLE IF EXISTS `quy_cach`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quy_cach` (
  `ma_quy_cach` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ma_san_pham` bigint unsigned NOT NULL,
  `sku` varchar(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
  `ten_quy_cach` varchar(150) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `thu_tu` int unsigned NOT NULL DEFAULT '0',
  `gia_ban` bigint unsigned NOT NULL,
  `so_luong_ton` int unsigned NOT NULL DEFAULT '0',
  `hien_thi` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`ma_quy_cach`),
  UNIQUE KEY `sku` (`sku`),
  UNIQUE KEY `uq_quy_cach_san_pham_ten` (`ma_san_pham`,`ten_quy_cach`),
  KEY `idx_quy_cach_san_pham_hien_thi` (`ma_san_pham`,`hien_thi`,`thu_tu`),
  CONSTRAINT `quy_cach_ibfk_1` FOREIGN KEY (`ma_san_pham`) REFERENCES `san_pham` (`ma_san_pham`),
  CONSTRAINT `quy_cach_chk_1` CHECK (((char_length(trim(`sku`)) > 0) and (char_length(`sku`) = char_length(trim(`sku`))))),
  CONSTRAINT `quy_cach_chk_2` CHECK ((char_length(trim(`ten_quy_cach`)) > 0)),
  CONSTRAINT `quy_cach_chk_3` CHECK ((`gia_ban` > 0)),
  CONSTRAINT `quy_cach_chk_4` CHECK ((`hien_thi` in (0,1)))
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `quy_cach`
--

LOCK TABLES `quy_cach` WRITE;
/*!40000 ALTER TABLE `quy_cach` DISABLE KEYS */;
INSERT INTO `quy_cach` VALUES (1,1,'KN-YDP70','Hũ 70 ml',0,37000,60,1),(2,1,'KN-YDP70L6','Lốc 6 hũ × 70 ml',1,216000,18,1),(3,1,'KN-YDP70HQ','Hộp quà 6 hũ × 70 ml',2,240000,18,1),(4,2,'KN-YKT70','Hũ 70 ml',0,38000,60,1),(5,2,'KN-YKT70L6','Lốc 6 hũ × 70 ml',1,228000,18,1),(6,3,'KN-YKC70','Hũ 70 ml',0,38000,60,1),(7,3,'KN-YKC70L6','Lốc 6 hũ × 70 ml',1,228000,18,1),(8,4,'DT-YDP70','Hũ 70 ml',0,45000,60,1),(9,4,'DT-YDP70C','Khay 6 hũ × 70 ml',1,254000,18,1),(10,4,'DT-YDP70L6','Lốc 6 hũ × 70 ml',2,264000,18,1),(11,4,'DT-YDP70HQ','Hộp quà 6 hũ × 70 ml',3,290000,18,1),(12,5,'DT-YK70','Hũ 70 ml',0,46000,60,1),(13,5,'DT-YK70C','Khay 6 hũ × 70 ml',1,266000,18,1),(14,5,'DT-YK70L6','Lốc 6 hũ × 70 ml',2,276000,18,1),(15,6,'DT-YKD70','Hũ 70 ml',0,45000,60,1),(16,6,'DT-YKD70HQ','Hộp quà 6 hũ × 70 ml',1,290000,18,1),(17,7,'DT-YTV70','Hũ 70 ml',0,50000,60,1),(18,7,'DT-YTV70L6','Lốc 6 hũ × 70 ml',1,300000,18,1),(19,7,'DT-YTV70HQ','Hộp quà 6 hũ × 70 ml',2,320000,18,1),(20,8,'DT-YDT70','Hũ 70 ml',0,60000,60,1),(21,8,'DT-YDT70L6','Lốc 6 hũ × 70 ml',1,360000,18,1),(22,8,'DT-YDT70HQ','Hộp quà 6 hũ × 70 ml',2,380000,18,1),(23,9,'DT-STK70','Hũ 70 ml',0,60000,40,1),(24,9,'DT-STK70C4','Khay 4 hũ × 70 ml',1,230000,18,1),(25,10,'DT-YT800','Thố 800 g',0,1200000,4,1),(26,11,'DT-RT100','Túi zip 100 g',0,70000,60,1),(27,11,'DT-RH100','Hộp 100 g (5 gói)',1,85000,18,1),(28,11,'DT-RH240','Hộp 240 g (12 gói)',2,190000,18,1),(29,12,'TTRN','Hộp 15 cây',0,70000,60,1),(30,13,'CYRN','Chén lẻ Rong nho',0,110000,60,1),(31,13,'CYNV','Chén lẻ Ngũ vị',1,110000,18,1),(32,13,'CYH2','Hộp 2 chén (1 rong nho, 1 ngũ vị)',2,250000,18,1),(33,13,'CYH4','Hộp 4 chén (2 rong nho, 2 ngũ vị)',3,480000,18,1),(34,13,'HCYTT','Hộp Premium 4 chén (2 rong nho, 2 ngũ vị)',4,600000,3,1),(35,14,'TM4V','Hộp 12 gói',0,216000,0,1),(36,5,'DT-YK70HQ','Hộp quà 6 hũ x 70ml',3,296000,48,1),(37,12,'TTRN500','Túi lưới 500g',1,60000,145,1),(38,12,'TTRN1000','Túi lưới 1000g',2,120000,110,1),(39,15,'BJVD','Hộp vị dâu',0,300000,80,1),(40,15,'BJVDL','Hộp vị dưa lưới',1,300000,75,1),(41,15,'BJVX','Hộp vị xoài',2,300000,78,1),(42,15,'BJVV','Hộp vị vải',3,300000,70,1),(43,15,'BJVVQ','Hộp vị việt quất',4,300000,68,1),(44,16,'KS-RN100','Hộp 100g (5 gói)',0,85000,90,1);
/*!40000 ALTER TABLE `quy_cach` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `quy_cach_khuyen_mai`
--

DROP TABLE IF EXISTS `quy_cach_khuyen_mai`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quy_cach_khuyen_mai` (
  `ma_quy_cach` bigint unsigned NOT NULL,
  `ma_khuyen_mai` bigint unsigned NOT NULL,
  PRIMARY KEY (`ma_quy_cach`,`ma_khuyen_mai`),
  KEY `ma_khuyen_mai` (`ma_khuyen_mai`),
  CONSTRAINT `quy_cach_khuyen_mai_ibfk_1` FOREIGN KEY (`ma_quy_cach`) REFERENCES `quy_cach` (`ma_quy_cach`) ON DELETE CASCADE,
  CONSTRAINT `quy_cach_khuyen_mai_ibfk_2` FOREIGN KEY (`ma_khuyen_mai`) REFERENCES `khuyen_mai` (`ma_khuyen_mai`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `quy_cach_khuyen_mai`
--

LOCK TABLES `quy_cach_khuyen_mai` WRITE;
/*!40000 ALTER TABLE `quy_cach_khuyen_mai` DISABLE KEYS */;
INSERT INTO `quy_cach_khuyen_mai` VALUES (17,1),(29,2),(20,3);
/*!40000 ALTER TABLE `quy_cach_khuyen_mai` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `san_pham`
--

DROP TABLE IF EXISTS `san_pham`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `san_pham` (
  `ma_san_pham` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ma_danh_muc` bigint unsigned NOT NULL,
  `ten_san_pham` varchar(255) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `slug` varchar(255) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `thuong_hieu` varchar(150) COLLATE utf8mb4_unicode_520_ci DEFAULT NULL,
  `mo_ta` text COLLATE utf8mb4_unicode_520_ci,
  `thanh_phan` text COLLATE utf8mb4_unicode_520_ci,
  `cach_dung` text COLLATE utf8mb4_unicode_520_ci,
  `khong_duong` tinyint DEFAULT NULL,
  `hien_thi` tinyint NOT NULL DEFAULT '1',
  PRIMARY KEY (`ma_san_pham`),
  UNIQUE KEY `slug` (`slug`),
  KEY `idx_san_pham_danh_muc_hien_thi` (`ma_danh_muc`,`hien_thi`),
  CONSTRAINT `san_pham_ibfk_1` FOREIGN KEY (`ma_danh_muc`) REFERENCES `danh_muc` (`ma_danh_muc`),
  CONSTRAINT `san_pham_chk_1` CHECK ((`khong_duong` in (0,1))),
  CONSTRAINT `san_pham_chk_2` CHECK ((`hien_thi` in (0,1)))
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `san_pham`
--

LOCK TABLES `san_pham` WRITE;
/*!40000 ALTER TABLE `san_pham` DISABLE KEYS */;
INSERT INTO `san_pham` VALUES (1,1,'KhaNest - Yến chưng đường phèn 70ml','khanest-yen-chung-duong-phen-70ml','KhaNest','KhaNest - Yến chưng đường phèn 70ml · KhaNest - Lốc yến chưng đường phèn (6 hũ) · KhaNest - Hộp quà yến chưng đường phèn (6 hũ)','Mỗi lọ 70 ml: nước, đường phèn 5,4 g, sợi yến tươi 3,6 g, rong nho 250 mg; Calci lactat (INS 327), Agar (INS 406), Guar gum (INS 412), Xanthan gum (INS 415), Natri alginat (INS 401), Natri benzoat (INS 211), hương liệu tổng hợp dùng trong thực phẩm.','Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(2,1,'Khanest - Yến chưng dành cho trẻ em Taurine + Lysine','khanest-yen-chung-danh-cho-tre-em-taurine-lysine','KhaNest','Khanest - Yến chưng dành cho trẻ em Taurine + Lysine · Khanest - Lốc yến chưng dành cho trẻ em Taurine + Lysine','Mỗi lọ 70 ml: nước, sợi yến tươi 3,6 g, đường phèn, rong nho 250 mg, Lysine 40 mg, Taurine 40 mg, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.','Theo nhãn: tùy nhu cầu, dùng từ 2 lọ/ngày; nhu cầu dinh dưỡng không vượt quá 200 mg Taurin/ngày cho trẻ. Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(3,1,'Khanest - Yến chưng dành cho trẻ em Canxi','khanest-yen-chung-danh-cho-tre-em-canxi','KhaNest','Khanest - Yến chưng dành cho trẻ em Canxi · Khanest - Lốc yến chưng dành cho trẻ em Canxi',NULL,'Theo nhãn: trẻ 3–12 tuổi dùng 2 lọ/ngày hoặc theo thể trạng và độ tuổi; nhãn nêu nhu cầu Canxi 500–1.000 mg/ngày. Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(4,1,'DTNest - Yến chưng đường phèn 70ml','dtnest-yen-chung-duong-phen-70ml','DTNest','DTNest - Yến chưng đường phèn 70ml · DTNest - Khay màng co yến chưng đường phèn (6 hũ) · DTNest - Lốc yến chưng đường phèn (6 hũ) · DTNest - Hộp quà yến chưng đường phèn (6 hũ)','Mỗi lọ 70 ml: nước, sợi yến tươi 6 g, đường phèn 6 g, rong nho 250 mg, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.','Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(5,1,'DTNest - Yến chưng dành cho trẻ em 70ml','dtnest-yen-chung-danh-cho-tre-em-70ml','DTNest','DTNest - Yến chưng dành cho trẻ em 70ml · DTNest - Khay màng co yến chưng dành cho trẻ em (6 hũ) · DTNest - Lốc yến chưng dành cho trẻ em (6 hũ)','Mỗi lọ 70 ml: nước, sợi yến tươi 6 g, đường phèn, rong nho 250 mg, Taurine 35 mg, Lysine 35 mg, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.','Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(6,1,'DTNest - Yến chưng không đường 70ml','dtnest-yen-chung-khong-duong-70ml','DTNest','DTNest - Yến chưng không đường 70ml · DTNest - Hộp quà yến chưng không đường (6 hũ)','Mỗi lọ 70 ml: nước, sợi yến tươi 6 g, Isomalt 0,6 g, rong nho 250 mg, Acesulfam kali, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.','Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',1,1),(7,1,'DTNest - Yến chưng đường phèn tứ vị 70ml','dtnest-yen-chung-duong-phen-tu-vi-70ml','DTNest','DTNest - Yến chưng đường phèn tứ vị 70ml · DTNest - Lốc yến chưng đường phèn tứ vị (6 hũ) · DTNest - Hộp quà yến chưng đường phèn tứ vị (6 hũ)','Mỗi lọ 70 ml: nước, sợi yến tươi 6 g, đường phèn, rong nho 250 mg, long nhãn 1,1 g, hạt sen 0,5 g, kỷ tử 0,4 g, đông trùng hạ thảo 0,07 g, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.','Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(8,1,'DTNest - Yến chưng đông trùng hạ thảo 70ml','dtnest-yen-chung-dong-trung-ha-thao-70ml','DTNest','DTNest - Yến chưng đông trùng hạ thảo 70ml · DTNest - Lốc yến đông trùng hạ thảo (6 hũ) · DTNest - Hộp quà yến đông trùng hạ thảo (6 hũ)','Mỗi lọ 70 ml: nước, sợi yến tươi 6 g, đường phèn, rong nho 250 mg, đông trùng hạ thảo 0,2 g, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.','Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(9,1,'DTNest - TPBS Sữa yến dành cho trẻ em 70ml','dtnest-tpbs-sua-yen-danh-cho-tre-em-70ml','DTNest','DTNest - TPBS Sữa yến dành cho trẻ em 70ml · DTNest - Khay màng co TPBS Sữa yến dành cho trẻ em (4 hũ)','Mỗi lọ 70 ml: nước, sợi yến tươi 6 g, đường phèn, bột sữa 7% (Whole milk, Premium Creamer), Taurin 50 mg, Canxi 30 mg, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, chất nhũ hóa Acidmilk, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.','Theo nhãn: tùy nhu cầu nên dùng 1 lọ/ngày; nhu cầu dinh dưỡng không vượt quá 200 mg Taurin/ngày cho trẻ. Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(10,1,'DTNest - Yến tươi thố 800g','dtnest-yen-tuoi-tho-800g','DTNest','DTNest - Yến tươi thố 800g','Sợi yến tươi 20%, nước, chất làm dày INS 327, INS 412, INS 415, INS 401.','Rã đông trước khi sử dụng. Có thể chưng kèm hoặc chế biến với táo, hạt sen, kỷ tử, hạt chia, đường phèn tùy nhu cầu.',NULL,1),(11,2,'Okinawa - Rong nho tách nước','okinawa-rong-nho-tach-nuoc','Okinawa','Okinawa - Rong nho tách nước (Gói zip 100g) · Okinawa - Rong nho tách nước 100gr (Hộp 5 gói) · Okinawa - Rong nho tách nước 240gr (Hộp 12 gói)','Hộp 240 g: Rong nho tách nước 90%, nước muối bão hòa 10%.','Hộp 240 g: Rửa 2–3 lần cho bớt mặn, ngâm nước sạch khoảng 3 phút. Vớt rong, ngâm nước đá khoảng 2–3 phút. Dùng như rau xanh với nước chấm hoặc salad, sushi và món chế biến sẵn.',NULL,1),(12,2,'Okinawa - Thạch thanh rong nho','okinawa-thach-thanh-rong-nho','Okinawa','Thạch thanh rong nho (15 cây/Hộp)','Nhãn vị táo xanh (tiếng Anh): nước, đường, chiết xuất rong nho 5%, tinh chất táo xanh 1,5%, bột thạch 1%, chất điều chỉnh độ acid E296/E330/E331, chất bảo quản E202/E211, hương táo xanh, màu thực phẩm tổng hợp E150d.','Sản phẩm ăn liền, ngon hơn khi để lạnh.',NULL,1),(13,1,'DTNest - Chè Yến cao cấp','dtnest-che-yen-cao-cap','DTNest','Chè Yến Rong nho (chén) · Chè Yến Ngũ vị (chén) · Hộp 2 chè yến cao cấp (1 rong nho, 1 ngũ vị) · Hộp chè yến cao cấp (2 rong nho, 2 ngũ vị) · Hộp chè yến cao cấp Premium (2 rong nho, 2 ngũ vị)','Chè tổ yến rong nho: Nước, sợi yến tươi 12 g, rong nho 12 g, đường phèn, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, Chlorophyllins, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.\nChè tổ yến ngũ vị: Nước, sợi yến tươi 12 g, đường phèn, rong nho 3 g, táo đỏ 3 g, long nhãn 1,1 g, hạt sen 0,5 g, kỷ tử 0,4 g, Calci lactat, Agar, Guar gum, Xanthan gum, Natri alginat, Chlorophyllins, Natri benzoat, hương liệu tổng hợp dùng trong thực phẩm.','Chè tổ yến rong nho: Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.\nChè tổ yến ngũ vị: Lắc nhẹ trước khi dùng. Dùng ngay sau khi mở nắp. Ngon hơn khi dùng lạnh.',NULL,1),(14,2,'Okinawa - Thạch mềm rong nho 4 vị','okinawa-thach-mem-rong-nho-4-vi','Okinawa','Thạch mềm rong nho 4 vị','Nước trái cây từ nước ép trái cây cô đặc 75%, chiết xuất rong nho 5%, đường phèn 5%, Caragenan 1%, bột Konjac 0,16%, chất điều chỉnh độ acid E296/E330/E332, Canxi 700 mg, Vitamin D3 20 IU, hương trái cây tổng hợp.','Dùng trực tiếp sau khi mở nắp, ngon hơn khi uống lạnh.',NULL,1),(15,1,'Baby Joy - Nước trái cây yến sào rong nho','baby-joy-nuoc-trai-cay-yen-sao-rong-nho','Baby Joy','Thức uống trái cây vị dâu kết hợp tổ yến sào và chiết xuất rong nho thơm ngon, giải khát bổ dưỡng cho bé.','Nước ép dâu tự nhiên, Tổ yến sào, Chiết xuất rong nho, Vitamin C.','Lắc đều trước khi uống, ngon hơn khi uống lạnh.',0,1),(16,2,'Khasea - Rong nho tách nước nguyên chất','khasea-rong-nho-tach-nuoc','Khasea','Rong nho biển Khánh Hòa tách nước thương hiệu Khasea giàu I-ốt, Omega 3 và khoáng chất biển tự nhiên.','100% Rong nho biển Khánh Hòa tách nước.','Ngâm nước sạch 3 phút cho nở đều, rửa lại nước đá và chấm sốt mè rang.',1,1);
/*!40000 ALTER TABLE `san_pham` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `san_pham_danh_muc`
--

DROP TABLE IF EXISTS `san_pham_danh_muc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `san_pham_danh_muc` (
  `ma_san_pham` bigint unsigned NOT NULL,
  `ma_danh_muc` bigint unsigned NOT NULL,
  PRIMARY KEY (`ma_san_pham`,`ma_danh_muc`),
  KEY `idx_san_pham_danh_muc_theo_danh_muc` (`ma_danh_muc`,`ma_san_pham`),
  CONSTRAINT `san_pham_danh_muc_ibfk_1` FOREIGN KEY (`ma_san_pham`) REFERENCES `san_pham` (`ma_san_pham`) ON DELETE CASCADE,
  CONSTRAINT `san_pham_danh_muc_ibfk_2` FOREIGN KEY (`ma_danh_muc`) REFERENCES `danh_muc` (`ma_danh_muc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `san_pham_danh_muc`
--

LOCK TABLES `san_pham_danh_muc` WRITE;
/*!40000 ALTER TABLE `san_pham_danh_muc` DISABLE KEYS */;
INSERT INTO `san_pham_danh_muc` VALUES (13,2),(15,2);
/*!40000 ALTER TABLE `san_pham_danh_muc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `xac_thuc_otp`
--

DROP TABLE IF EXISTS `xac_thuc_otp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `xac_thuc_otp` (
  `so_dien_thoai` varchar(10) COLLATE utf8mb4_unicode_520_ci NOT NULL,
  `ma_yeu_cau` varchar(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `ma_otp_hmac` varchar(255) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `tao_luc` bigint unsigned NOT NULL,
  `het_han_luc` bigint unsigned NOT NULL,
  `so_lan_thu` int unsigned NOT NULL DEFAULT '0',
  `da_dung_luc` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`so_dien_thoai`),
  UNIQUE KEY `ma_yeu_cau` (`ma_yeu_cau`),
  KEY `idx_xac_thuc_otp_het_han` (`het_han_luc`),
  CONSTRAINT `xac_thuc_otp_chk_1` CHECK (((char_length(`so_dien_thoai`) = 10) and (not(regexp_like(`so_dien_thoai`,_utf8mb4'[^0-9]'))))),
  CONSTRAINT `xac_thuc_otp_chk_2` CHECK ((char_length(trim(`ma_yeu_cau`)) > 0)),
  CONSTRAINT `xac_thuc_otp_chk_3` CHECK ((char_length(trim(`ma_otp_hmac`)) > 0)),
  CONSTRAINT `xac_thuc_otp_chk_4` CHECK ((`het_han_luc` > `tao_luc`)),
  CONSTRAINT `xac_thuc_otp_chk_5` CHECK (((`da_dung_luc` is null) or ((`da_dung_luc` >= `tao_luc`) and (`da_dung_luc` < `het_han_luc`))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `xac_thuc_otp`
--

LOCK TABLES `xac_thuc_otp` WRITE;
/*!40000 ALTER TABLE `xac_thuc_otp` DISABLE KEYS */;
INSERT INTO `xac_thuc_otp` VALUES ('0336700795','3722e067-c20a-4741-840d-a9805b5e05bd','41a02aa0576580de1e43422867982a65f196189b216702f803459a1b179a2d80',1798076871,1798077171,0,NULL),('0336700796','49f84895-e921-4aa5-a4f2-381b12efd3a6','16ba3bb03f38855f10408deb94aa7dfd8a1a371d9495b2f378ed13258216923d',1798080292,1798080592,1,1798080298),('0397996284','06f66242-9391-49ff-92b9-9b8008d173c4','fed5231729d49a4eb35d48257123b6f04f07e4947b3939f0e664fcbb9a2fa023',1798074416,1798074716,0,NULL),('0397996285','0de458a4-32e3-4e99-84fc-07b91e9b45cf','53257407ce250e72b86f940fc2f46092e61e326de76760380375be1fe2ca862b',1798074433,1798074733,0,NULL),('0908111222','424bfe4e-90d2-4c3c-98e3-a4a1b9fdda0a','8acc5cb3ee8c79fc653a2672bbe2663a5f9a4e031734d7928814566247856924',1798078481,1798078781,0,NULL),('0908111223','643e2ec3-5fa6-42a1-bc3b-1f377334ea01','e0025c9c4935989d826ab2f2b25a325f0b750f7eafc79bf41ba57afa80d1268b',1798078495,1798078795,1,1798078495),('0987456321','b1953720-cc12-4785-841c-2f76602da1cc','c64e41540396d2f01b819fd452a97486d3841a5554ab94af7767f8aa5ce6bd97',1798076902,1798077202,0,NULL);
/*!40000 ALTER TABLE `xac_thuc_otp` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'dt_web_connect_api'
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
