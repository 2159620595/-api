-- MySQL dump 10.13  Distrib 8.4.7, for Linux (x86_64)
--
-- Host: localhost    Database: fresh_harvest
-- ------------------------------------------------------
-- Server version	8.4.7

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
-- Table structure for table `addresses`
--

DROP TABLE IF EXISTS `addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `addresses` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL COMMENT '用户ID',
  `recipient_name` varchar(100) NOT NULL COMMENT '收货人姓名',
  `phone` varchar(20) NOT NULL COMMENT '联系电话',
  `region` varchar(100) DEFAULT NULL COMMENT '省/市/区',
  `detailed_address` text NOT NULL COMMENT '详细地址',
  `label` varchar(50) DEFAULT NULL COMMENT '地址标签（如：家/公司）',
  `is_default` tinyint(1) DEFAULT '0' COMMENT '是否默认地址',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_default` (`is_default`),
  CONSTRAINT `addresses_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='收货地址表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `addresses`
--

LOCK TABLES `addresses` WRITE;
/*!40000 ALTER TABLE `addresses` DISABLE KEYS */;
INSERT INTO `addresses` VALUES (1,1,'张三','13800138001','广东省广州市天河区','天河路123号','家',1,'2025-10-17 13:21:27','2025-10-17 13:21:27'),(2,1,'张三','13800138001','广东省广州市越秀区','中山路456号公司大厦8楼','公司',0,'2025-10-17 13:21:27','2025-10-17 13:21:27'),(3,2,'李四','13800138002','上海市浦东新区','陆家嘴环路789号','家',1,'2025-10-17 13:21:27','2025-10-17 13:21:27'),(7,6,'黄小明','13132999845','广西壮族自治区 崇左市 江州区','广西理工职业技术学院','学校',1,'2025-10-17 14:25:23','2025-10-21 18:03:53'),(8,6,'1213','13131313131','广西壮族自治区 南宁市 兴宁区','哇哇哇哇1111212','家',0,'2025-10-18 13:36:51','2025-10-21 18:03:53'),(9,6,'12121212','13132999845','河北省 秦皇岛市 北戴河区','121212','朋友家',0,'2025-10-21 17:28:55','2025-10-21 18:03:41');
/*!40000 ALTER TABLE `addresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `balance_transactions`
--

DROP TABLE IF EXISTS `balance_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `balance_transactions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `transaction_type` enum('recharge','purchase','refund','bonus','deduction') NOT NULL COMMENT '交易类型',
  `amount` decimal(10,2) NOT NULL COMMENT '变动金额(正数为增加，负数为减少)',
  `balance_before` decimal(10,2) NOT NULL COMMENT '变动前余额',
  `balance_after` decimal(10,2) NOT NULL COMMENT '变动后余额',
  `related_id` int DEFAULT NULL COMMENT '关联记录ID(如订单ID、充值记录ID等)',
  `description` varchar(255) DEFAULT NULL COMMENT '交易描述',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_transaction_type` (`transaction_type`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_balance_transactions_user_type` (`user_id`,`transaction_type`),
  CONSTRAINT `balance_transactions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='余额变动记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `balance_transactions`
--

LOCK TABLES `balance_transactions` WRITE;
/*!40000 ALTER TABLE `balance_transactions` DISABLE KEYS */;
INSERT INTO `balance_transactions` VALUES (1,6,'recharge',100.00,0.00,100.00,1,'充值到账 ¥100.00 (微信支付)','2025-10-05 09:15:25'),(2,6,'recharge',100.00,100.00,200.00,2,'充值到账 ¥100.00 (支付宝)','2025-10-08 14:32:15'),(3,6,'recharge',330.00,200.00,530.00,3,'充值到账 ¥330.00 (微信支付，含赠送¥30)','2025-10-12 16:45:38'),(4,6,'recharge',6500.00,530.00,7030.00,4,'充值到账 ¥6500.00 (银行卡，含赠送¥1500)','2025-10-15 10:20:20'),(5,6,'recharge',6500.00,7030.00,13530.00,5,'充值到账 ¥6500.00 (支付宝，含赠送¥1500)','2025-10-18 13:55:45'),(6,6,'purchase',-20.99,13530.00,13509.01,77,'订单支付: ORD1760975986654M9DF0CHT2','2025-10-18 15:30:25'),(7,6,'purchase',-20.99,13509.01,13488.02,78,'订单支付: ORD1760975992430DBGWEMNUQ','2025-10-18 18:22:18'),(8,6,'purchase',-25.99,13488.02,13462.03,79,'订单支付: ORD17609760016335JPMI6WBM','2025-10-19 10:45:32'),(9,6,'purchase',-20.99,13462.03,13441.04,80,'订单支付: ORD1760976008633FJFGR2ZPV','2025-10-19 14:18:55'),(10,6,'purchase',-20.99,13441.04,13420.05,81,'订单支付: ORD176097603283904OMWK1QB','2025-10-19 16:25:40'),(11,6,'purchase',-20.99,13420.05,13399.06,83,'订单支付: ORD1760976042165GS45ORH5E','2025-10-19 19:38:28'),(12,6,'purchase',-20.99,13399.06,13378.07,84,'订单支付: ORD1760976066322CXUJLG90B','2025-10-19 21:15:12'),(13,6,'purchase',-29.99,13378.07,13348.08,85,'订单支付: ORD176097611012730J2OTUT0','2025-10-20 09:42:36'),(14,6,'purchase',-12.99,13348.08,13335.09,86,'订单支付: ORD1760976367193U8XZ9I356','2025-10-20 12:28:45'),(15,6,'recharge',100.00,13335.09,13435.09,6,'充值到账 ¥100.00 (微信支付)','2025-10-19 11:28:20'),(16,6,'recharge',100.00,13435.09,13535.09,7,'充值到账 ¥100.00 (支付宝)','2025-10-20 16:33:22'),(17,6,'recharge',100.00,13535.09,13635.09,8,'充值到账 ¥100.00 (微信支付)','2025-10-20 20:18:50'),(18,6,'purchase',-12.99,13635.09,13622.10,87,'订单支付: ORD17609784450903AL4VUG4J','2025-10-20 21:05:30'),(19,6,'recharge',100.00,13622.10,13722.10,9,'充值到账 ¥100.00','2025-10-21 00:39:54'),(20,6,'purchase',-12.99,13722.10,13709.11,88,'订单支付: ORD1761008408715TU27XKBNZ','2025-10-21 01:00:09'),(21,6,'purchase',-20.99,13709.11,13688.12,89,'订单支付: ORD17610084709010U05Y9LXZ','2025-10-21 01:01:55'),(22,6,'purchase',-20.99,13688.12,13667.13,90,'订单支付: ORD1761008721200UTEVO3M6Y','2025-10-21 01:05:37'),(23,6,'purchase',-20.99,13667.13,13646.14,93,'订单支付: ORD17610089830639HN02ZBRC','2025-10-21 01:09:48'),(24,6,'purchase',-12.99,13646.14,13633.15,94,'订单支付: ORD17610215903353NCD3OWVM','2025-10-21 04:39:51'),(25,6,'purchase',-20.99,13633.15,13612.16,95,'订单支付: ORD176102310406998J2W14PW','2025-10-21 05:05:06'),(26,6,'purchase',-20.99,13612.16,13591.17,92,'订单支付: ORD1761008977732S7L0OS191','2025-10-21 05:36:47'),(27,6,'purchase',-20.99,13591.17,13570.18,91,'订单支付: ORD1761008808567YEOJ8YSHB','2025-10-21 05:36:53'),(28,6,'purchase',-37.99,13570.18,13532.19,97,'订单支付: ORD1761030221533C23N8Z9ZF','2025-10-21 07:03:43'),(29,6,'purchase',-37.99,13532.19,13494.20,98,'订单支付: ORD17610310225098EPQD6RXD','2025-10-21 07:17:03'),(30,6,'purchase',-18.99,13494.20,13475.21,103,'订单支付: ORD1761034111109B1RMT1FBQ','2025-10-21 08:08:32'),(31,6,'purchase',-20.99,13475.21,13454.22,105,'订单支付: ORD1761034132401ZIOA1HIAS','2025-10-21 08:08:53'),(32,6,'purchase',-37.99,13454.22,13416.23,106,'订单支付: ORD1761038444588W7TCU12QD','2025-10-21 09:20:45'),(33,6,'purchase',-20.99,13416.23,13395.24,104,'订单支付: ORD1761034119631EILMF01BY','2025-10-21 09:20:49'),(34,6,'purchase',-24.99,13395.24,13370.25,107,'订单支付: ORD1761041092504ZNLVNCUHS','2025-10-21 10:04:53'),(35,6,'recharge',330.00,13370.25,13700.25,10,'充值到账 ¥330.00','2025-10-21 10:05:49'),(36,6,'purchase',-18.99,13700.25,13681.26,102,'订单支付: ORD1761034046216QIIAJU49U','2025-10-21 10:06:06'),(37,6,'purchase',-20.99,13681.26,13660.27,108,'订单支付: ORD1761041192530PBQ4AVMD3','2025-10-21 10:06:33'),(38,6,'purchase',-12.99,13660.27,13647.28,109,'订单支付: ORD1761043488545FC8X2BVNL','2025-10-21 10:44:50'),(39,6,'recharge',6500.00,13647.28,20147.28,11,'充值到账 ¥6500.00','2025-10-21 10:46:21'),(40,6,'purchase',-12.99,20147.28,20134.29,110,'订单支付: ORD1761055379983HWF0OXW4Z','2025-10-21 14:03:00'),(41,6,'purchase',-37.99,20134.29,20096.30,111,'订单支付: ORD1761134723658XYT8SPLFD','2025-10-22 12:05:24'),(42,6,'purchase',-12.99,20096.30,20083.31,112,'订单支付: ORD1761220014887GD22U6BWW','2025-10-23 11:46:56');
/*!40000 ALTER TABLE `balance_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `banners`
--

DROP TABLE IF EXISTS `banners`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `banners` (
  `id` int NOT NULL AUTO_INCREMENT,
  `image_url` varchar(255) NOT NULL COMMENT '图片URL',
  `link_url` varchar(255) DEFAULT NULL COMMENT '跳转链接',
  `sort_order` int DEFAULT '0' COMMENT '排序',
  `is_active` tinyint(1) DEFAULT '1' COMMENT '是否启用',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_sort` (`sort_order`),
  KEY `idx_active` (`is_active`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='轮播图表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `banners`
--

LOCK TABLES `banners` WRITE;
/*!40000 ALTER TABLE `banners` DISABLE KEYS */;
INSERT INTO `banners` VALUES (1,'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=800&h=400&fit=crop','/products/seasonal',1,1,'2025-10-17 13:21:27'),(2,'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&h=400&fit=crop','/products/organic',2,1,'2025-10-17 13:21:27'),(3,'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&h=400&fit=crop','/promotions/weekly',3,1,'2025-10-17 13:21:27'),(4,'https://images.unsplash.com/photo-1610970881699-44a5587cabec?w=800&h=400&fit=crop','/products/fruits',4,1,'2025-10-17 13:21:27');
/*!40000 ALTER TABLE `banners` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cart`
--

DROP TABLE IF EXISTS `cart`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL COMMENT '用户ID',
  `product_id` int NOT NULL COMMENT '商品ID',
  `quantity` int NOT NULL DEFAULT '1' COMMENT '数量',
  `selected` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否选中（0=未选中，1=选中）',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '添加时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_cart_item` (`user_id`,`product_id`),
  KEY `product_id` (`product_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_user_product` (`user_id`,`product_id`),
  CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cart_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=206 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='购物车表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart`
--

LOCK TABLES `cart` WRITE;
/*!40000 ALTER TABLE `cart` DISABLE KEYS */;
/*!40000 ALTER TABLE `cart` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL COMMENT '分类名称',
  `name_en` varchar(50) DEFAULT NULL COMMENT '英文名称',
  `icon` varchar(255) DEFAULT NULL COMMENT '图标URL',
  `sort_order` int DEFAULT '0' COMMENT '排序',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_sort` (`sort_order`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='商品分类表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'时令水果','Seasonal Fruits','https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=300&h=300&fit=crop',1,'2025-10-17 13:21:27'),(2,'新鲜蔬菜','Fresh Vegetables','https://images.unsplash.com/photo-1540420773420-3366772f4999?w=300&h=300&fit=crop',2,'2025-10-17 13:21:27'),(3,'健康果汁','Healthy Juices','https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=300&h=300&fit=crop',3,'2025-10-17 13:21:27'),(4,'有机食品','Organic Greens','https://images.unsplash.com/photo-1560493676-04071c5f467b?w=300&h=300&fit=crop',4,'2025-10-17 13:21:27');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `favorites`
--

DROP TABLE IF EXISTS `favorites`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `favorites` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL COMMENT '用户ID',
  `product_id` int NOT NULL COMMENT '商品ID',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_favorite` (`user_id`,`product_id`),
  KEY `product_id` (`product_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_user_product_fav` (`user_id`,`product_id`),
  CONSTRAINT `favorites_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `favorites_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=201 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='收藏表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `favorites`
--

LOCK TABLES `favorites` WRITE;
/*!40000 ALTER TABLE `favorites` DISABLE KEYS */;
INSERT INTO `favorites` VALUES (1,1,1,'2025-10-17 13:21:27'),(2,1,3,'2025-10-17 13:21:27'),(3,1,5,'2025-10-17 13:21:27'),(4,2,2,'2025-10-17 13:21:27'),(5,2,16,'2025-10-17 13:21:27'),(60,4,101,'2025-10-13 18:25:21'),(72,3,5,'2025-10-12 18:25:21'),(74,2,124,'2025-10-07 18:25:21'),(75,3,12,'2025-10-10 18:25:21'),(79,2,5,'2025-10-10 18:25:21'),(103,2,104,'2025-10-22 18:25:30'),(105,4,3,'2025-10-08 18:25:30'),(106,1,7,'2025-10-14 18:25:30'),(107,6,75,'2025-10-09 18:25:30'),(109,6,12,'2025-10-26 18:25:30'),(111,4,124,'2025-10-10 18:25:30'),(112,6,7,'2025-10-10 18:25:30'),(114,4,5,'2025-10-26 18:25:30'),(124,3,127,'2025-09-06 19:21:57'),(125,2,118,'2025-09-15 19:21:57'),(127,4,103,'2025-09-22 19:21:57'),(128,4,94,'2025-09-30 19:21:57'),(151,1,75,'2025-10-04 19:21:57'),(153,2,204,'2025-10-02 19:21:57'),(154,6,16,'2025-10-12 19:21:57'),(155,6,2,'2025-10-22 19:21:57'),(156,3,103,'2025-10-16 19:21:57'),(158,6,88,'2025-10-20 19:21:57'),(164,1,58,'2025-10-23 19:34:14'),(166,6,57,'2025-10-23 19:34:14'),(174,4,59,'2025-10-22 19:34:14'),(176,4,57,'2025-10-19 19:34:14'),(188,6,58,'2025-10-07 19:34:14'),(190,2,59,'2025-10-20 19:34:14'),(194,1,57,'2025-10-14 19:34:14'),(195,3,57,'2025-10-10 19:34:14');
/*!40000 ALTER TABLE `favorites` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membership_levels`
--

DROP TABLE IF EXISTS `membership_levels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membership_levels` (
  `id` int NOT NULL AUTO_INCREMENT,
  `level_name` varchar(20) NOT NULL COMMENT '等级名称',
  `level_icon` varchar(10) DEFAULT NULL COMMENT '等级图标',
  `min_amount` decimal(10,2) NOT NULL COMMENT '最低消费金额',
  `discount_rate` decimal(3,2) DEFAULT '1.00' COMMENT '折扣率(1.00为无折扣)',
  `benefits` text COMMENT '会员特权描述',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_level_name` (`level_name`)
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='会员等级配置表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membership_levels`
--

LOCK TABLES `membership_levels` WRITE;
/*!40000 ALTER TABLE `membership_levels` DISABLE KEYS */;
INSERT INTO `membership_levels` VALUES (1,'普通会员','🥉',0.00,1.00,'基础购物体验','2025-10-20 14:26:10','2025-10-20 14:26:10'),(2,'白银会员','🥈',500.00,0.95,'享受9.5折优惠','2025-10-20 14:26:10','2025-10-20 14:26:10'),(3,'黄金会员','🥇',2000.00,0.90,'享受9折优惠，专属客服','2025-10-20 14:26:10','2025-10-20 14:26:10'),(4,'钻石会员','💎',5000.00,0.85,'享受8.5折优惠，优先发货','2025-10-20 14:26:10','2025-10-20 14:26:10');
/*!40000 ALTER TABLE `membership_levels` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL COMMENT '订单ID',
  `product_id` int NOT NULL COMMENT '商品ID',
  `product_name` varchar(100) DEFAULT NULL COMMENT '商品名称',
  `product_image` varchar(255) DEFAULT NULL COMMENT '商品图片',
  `quantity` int NOT NULL COMMENT '购买数量',
  `price` decimal(10,2) NOT NULL COMMENT '购买单价',
  `subtotal` decimal(10,2) NOT NULL COMMENT '小计',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  KEY `idx_order` (`order_id`),
  KEY `idx_product_name` (`product_name`),
  CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=119 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='订单明细表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (66,63,2,'新鲜香蕉','https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400&h=400&fit=crop',1,1.99,1.99,'2025-10-19 22:29:29'),(67,64,12,'台湾凤梨','https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400&h=400&fit=crop',1,16.99,16.99,'2025-10-19 23:10:01'),(68,65,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-19 23:12:26'),(69,66,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-19 23:12:27'),(70,67,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-19 23:41:01'),(72,69,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-19 23:41:04'),(73,70,35,'混合果蔬汁','https://images.unsplash.com/photo-1610970881699-44a5587cabec?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-20 11:28:53'),(74,71,12,'台湾凤梨','https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400&h=400&fit=crop',1,16.99,16.99,'2025-10-20 22:09:35'),(75,72,5,'智利车厘子','https://images.unsplash.com/photo-1559181567-c3190ca9959b?w=400&h=400&fit=crop',1,29.99,29.99,'2025-10-20 22:53:13'),(76,73,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-20 23:12:15'),(77,74,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-20 23:54:03'),(78,75,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-20 23:55:29'),(80,77,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-20 23:59:46'),(81,78,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-20 23:59:52'),(82,79,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 00:00:01'),(83,80,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 00:00:08'),(84,81,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 00:00:32'),(85,82,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 00:00:36'),(86,83,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 00:00:42'),(87,84,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 00:01:06'),(88,85,12,'台湾凤梨','https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400&h=400&fit=crop',1,16.99,16.99,'2025-10-21 00:01:50'),(89,86,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-21 00:06:07'),(90,87,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-21 00:40:45'),(91,88,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-21 09:00:08'),(92,89,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 09:01:10'),(93,90,35,'混合果蔬汁','https://images.unsplash.com/photo-1610970881699-44a5587cabec?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 09:05:21'),(94,91,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 09:06:48'),(95,92,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 09:09:37'),(96,93,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 09:09:43'),(97,94,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-21 12:39:50'),(98,95,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 13:05:04'),(99,96,12,'台湾凤梨','https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400&h=400&fit=crop',1,16.99,16.99,'2025-10-21 14:58:22'),(100,97,5,'智利车厘子','https://images.unsplash.com/photo-1559181567-c3190ca9959b?w=400&h=400&fit=crop',1,29.99,29.99,'2025-10-21 15:03:41'),(101,98,5,'智利车厘子','https://images.unsplash.com/photo-1559181567-c3190ca9959b?w=400&h=400&fit=crop',1,29.99,29.99,'2025-10-21 15:17:02'),(102,99,34,'葡萄汁','https://images.unsplash.com/photo-1553530666-ba11a7da3888?w=800&h=600&fit=crop',1,10.99,10.99,'2025-10-21 16:05:45'),(103,100,34,'葡萄汁','https://images.unsplash.com/photo-1553530666-ba11a7da3888?w=800&h=600&fit=crop',1,10.99,10.99,'2025-10-21 16:06:58'),(104,101,34,'葡萄汁','https://images.unsplash.com/photo-1553530666-ba11a7da3888?w=800&h=600&fit=crop',1,10.99,10.99,'2025-10-21 16:07:05'),(105,102,34,'葡萄汁','https://images.unsplash.com/photo-1553530666-ba11a7da3888?w=800&h=600&fit=crop',1,10.99,10.99,'2025-10-21 16:07:26'),(106,103,34,'葡萄汁','https://images.unsplash.com/photo-1553530666-ba11a7da3888?w=800&h=600&fit=crop',1,10.99,10.99,'2025-10-21 16:08:31'),(107,104,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 16:08:39'),(108,105,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 16:08:52'),(109,106,5,'智利车厘子','https://images.unsplash.com/photo-1559181567-c3190ca9959b?w=400&h=400&fit=crop',1,29.99,29.99,'2025-10-21 17:20:44'),(110,107,12,'台湾凤梨','https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400&h=400&fit=crop',1,16.99,16.99,'2025-10-21 18:04:52'),(111,108,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-21 18:06:32'),(112,109,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-21 18:44:48'),(113,110,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-21 22:02:59'),(114,111,5,'智利车厘子','https://images.unsplash.com/photo-1559181567-c3190ca9959b?w=400&h=400&fit=crop',1,29.99,29.99,'2025-10-22 20:05:23'),(115,112,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-23 19:46:54'),(116,113,3,'红富士苹果','https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',1,4.99,4.99,'2025-10-23 19:57:04'),(117,113,7,'海南芒果','https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-23 19:57:04'),(118,114,35,'混合果蔬汁','https://images.unsplash.com/photo-1610970881699-44a5587cabec?w=400&h=400&fit=crop',1,12.99,12.99,'2025-10-25 17:42:39');
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_reviews`
--

DROP TABLE IF EXISTS `order_reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_reviews` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `user_id` int NOT NULL,
  `rating` int NOT NULL,
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_order_review` (`order_id`,`user_id`),
  CONSTRAINT `order_reviews_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_reviews`
--

LOCK TABLES `order_reviews` WRITE;
/*!40000 ALTER TABLE `order_reviews` DISABLE KEYS */;
/*!40000 ALTER TABLE `order_reviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_status_history`
--

DROP TABLE IF EXISTS `order_status_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_status_history` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL COMMENT '订单ID',
  `status` varchar(50) NOT NULL COMMENT '状态代码',
  `status_name` varchar(50) DEFAULT NULL COMMENT '状态名称',
  `remark` text COMMENT '备注',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_order` (`order_id`),
  KEY `idx_order_created` (`order_id`,`created_at`),
  CONSTRAINT `order_status_history_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=478 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='订单状态历史表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_status_history`
--

LOCK TABLES `order_status_history` WRITE;
/*!40000 ALTER TABLE `order_status_history` DISABLE KEYS */;
INSERT INTO `order_status_history` VALUES (343,63,'pending','订单已创建',NULL,'2025-10-19 22:29:29'),(344,63,'processing','待发货',NULL,'2025-10-19 22:29:32'),(345,63,'shipped','已发货',NULL,'2025-10-19 23:09:20'),(346,63,'in_transit','运输中',NULL,'2025-10-19 23:09:49'),(347,64,'pending','订单已创建',NULL,'2025-10-19 23:10:01'),(348,64,'processing','待发货',NULL,'2025-10-19 23:10:05'),(349,64,'shipped','已发货',NULL,'2025-10-19 23:11:46'),(350,64,'in_transit','运输中',NULL,'2025-10-19 23:12:12'),(351,64,'delivered','已送达',NULL,'2025-10-19 23:12:14'),(352,65,'pending','订单已创建',NULL,'2025-10-19 23:12:26'),(353,66,'pending','订单已创建',NULL,'2025-10-19 23:12:27'),(354,66,'processing','待发货',NULL,'2025-10-19 23:12:30'),(355,66,'shipped','已发货',NULL,'2025-10-19 23:12:35'),(356,66,'in_transit','运输中',NULL,'2025-10-19 23:15:02'),(357,65,'processing','待发货',NULL,'2025-10-19 23:15:13'),(358,65,'shipped','已发货',NULL,'2025-10-19 23:15:31'),(359,67,'pending','订单已创建',NULL,'2025-10-19 23:41:01'),(361,69,'pending','订单已创建',NULL,'2025-10-19 23:41:04'),(362,69,'processing','待发货',NULL,'2025-10-19 23:41:07'),(363,69,'shipped','已发货',NULL,'2025-10-19 23:41:12'),(365,70,'pending','订单已创建',NULL,'2025-10-20 11:28:53'),(366,70,'processing','待发货',NULL,'2025-10-20 11:28:56'),(367,71,'pending','订单已创建',NULL,'2025-10-20 22:09:35'),(368,71,'processing','待发货',NULL,'2025-10-20 22:09:39'),(369,72,'pending','订单已创建',NULL,'2025-10-20 22:53:13'),(370,72,'processing','待发货',NULL,'2025-10-20 22:53:17'),(371,67,'processing','待发货',NULL,'2025-10-20 22:53:28'),(372,73,'pending','订单已创建',NULL,'2025-10-20 23:12:15'),(373,73,'processing','待发货',NULL,'2025-10-20 23:12:19'),(374,74,'pending','订单已创建',NULL,'2025-10-20 23:54:03'),(375,75,'pending','订单已创建',NULL,'2025-10-20 23:55:29'),(377,77,'pending','订单已创建',NULL,'2025-10-20 23:59:46'),(378,77,'processing','余额支付成功',NULL,'2025-10-20 23:59:47'),(379,78,'pending','订单已创建',NULL,'2025-10-20 23:59:52'),(380,78,'processing','余额支付成功',NULL,'2025-10-20 23:59:53'),(381,79,'pending','订单已创建',NULL,'2025-10-21 00:00:01'),(382,79,'processing','余额支付成功',NULL,'2025-10-21 00:00:02'),(383,80,'pending','订单已创建',NULL,'2025-10-21 00:00:08'),(384,80,'processing','余额支付成功',NULL,'2025-10-21 00:00:09'),(385,81,'pending','订单已创建',NULL,'2025-10-21 00:00:32'),(386,81,'processing','余额支付成功',NULL,'2025-10-21 00:00:33'),(387,82,'pending','订单已创建',NULL,'2025-10-21 00:00:36'),(388,82,'processing','支付成功',NULL,'2025-10-21 00:00:38'),(389,83,'pending','订单已创建',NULL,'2025-10-21 00:00:42'),(390,83,'processing','余额支付成功',NULL,'2025-10-21 00:00:42'),(391,84,'pending','订单已创建',NULL,'2025-10-21 00:01:06'),(392,84,'processing','余额支付成功',NULL,'2025-10-21 00:01:07'),(393,85,'pending','订单已创建',NULL,'2025-10-21 00:01:50'),(394,85,'processing','余额支付成功',NULL,'2025-10-21 00:01:51'),(395,86,'pending','订单已创建',NULL,'2025-10-21 00:06:07'),(396,86,'processing','余额支付成功',NULL,'2025-10-21 00:06:09'),(397,87,'pending','订单已创建',NULL,'2025-10-21 00:40:45'),(398,87,'processing','余额支付成功',NULL,'2025-10-21 00:40:45'),(399,88,'pending','订单已创建',NULL,'2025-10-21 09:00:08'),(400,88,'processing','余额支付成功',NULL,'2025-10-21 09:00:09'),(401,89,'pending','订单已创建',NULL,'2025-10-21 09:01:10'),(402,89,'processing','余额支付成功',NULL,'2025-10-21 09:01:55'),(403,90,'pending','订单已创建',NULL,'2025-10-21 09:05:21'),(404,90,'processing','余额支付成功',NULL,'2025-10-21 09:05:37'),(405,91,'pending','订单已创建',NULL,'2025-10-21 09:06:48'),(406,92,'pending','订单已创建',NULL,'2025-10-21 09:09:37'),(407,93,'pending','订单已创建',NULL,'2025-10-21 09:09:43'),(408,93,'processing','余额支付成功',NULL,'2025-10-21 09:09:48'),(409,94,'pending','订单已创建',NULL,'2025-10-21 12:39:50'),(410,94,'processing','余额支付成功',NULL,'2025-10-21 12:39:51'),(412,69,'in_transit','运输中',NULL,'2025-10-21 12:40:10'),(413,69,'delivered','已送达',NULL,'2025-10-21 12:40:13'),(414,95,'pending','订单已创建',NULL,'2025-10-21 13:05:04'),(415,95,'processing','余额支付成功',NULL,'2025-10-21 13:05:06'),(416,65,'in_transit','运输中',NULL,'2025-10-21 13:05:25'),(417,66,'delivered','用户确认收货',NULL,'2025-10-21 13:05:29'),(418,92,'processing','余额支付成功',NULL,'2025-10-21 13:36:47'),(419,91,'processing','余额支付成功',NULL,'2025-10-21 13:36:53'),(420,95,'shipped','已发货',NULL,'2025-10-21 13:36:58'),(421,94,'shipped','已发货',NULL,'2025-10-21 13:37:04'),(422,95,'in_transit','运输中',NULL,'2025-10-21 13:37:08'),(423,95,'delivered','已送达',NULL,'2025-10-21 13:37:13'),(424,96,'pending','订单已创建',NULL,'2025-10-21 14:58:22'),(425,97,'pending','订单已创建',NULL,'2025-10-21 15:03:41'),(426,97,'processing','余额支付成功',NULL,'2025-10-21 15:03:43'),(427,97,'shipped','已发货',NULL,'2025-10-21 15:14:17'),(428,98,'pending','订单已创建',NULL,'2025-10-21 15:17:02'),(429,98,'processing','余额支付成功',NULL,'2025-10-21 15:17:03'),(430,99,'pending','订单已创建',NULL,'2025-10-21 16:05:45'),(431,100,'pending','订单已创建',NULL,'2025-10-21 16:06:58'),(432,101,'pending','订单已创建',NULL,'2025-10-21 16:07:05'),(433,102,'pending','订单已创建',NULL,'2025-10-21 16:07:26'),(434,103,'pending','订单已创建',NULL,'2025-10-21 16:08:31'),(435,103,'processing','余额支付成功',NULL,'2025-10-21 16:08:32'),(436,104,'pending','订单已创建',NULL,'2025-10-21 16:08:39'),(437,105,'pending','订单已创建',NULL,'2025-10-21 16:08:52'),(438,105,'processing','余额支付成功',NULL,'2025-10-21 16:08:53'),(439,106,'pending','订单已创建',NULL,'2025-10-21 17:20:44'),(440,106,'processing','余额支付成功',NULL,'2025-10-21 17:20:45'),(441,104,'processing','余额支付成功',NULL,'2025-10-21 17:20:49'),(442,106,'shipped','已发货',NULL,'2025-10-21 17:20:51'),(443,106,'in_transit','运输中',NULL,'2025-10-21 17:20:53'),(444,106,'delivered','已送达',NULL,'2025-10-21 17:20:55'),(445,107,'pending','订单已创建',NULL,'2025-10-21 18:04:52'),(446,107,'processing','余额支付成功',NULL,'2025-10-21 18:04:53'),(447,107,'shipped','已发货',NULL,'2025-10-21 18:06:03'),(448,102,'processing','余额支付成功',NULL,'2025-10-21 18:06:06'),(449,105,'shipped','已发货',NULL,'2025-10-21 18:06:08'),(450,107,'in_transit','运输中',NULL,'2025-10-21 18:06:12'),(451,107,'delivered','已送达',NULL,'2025-10-21 18:06:14'),(452,108,'pending','订单已创建',NULL,'2025-10-21 18:06:32'),(453,108,'processing','余额支付成功',NULL,'2025-10-21 18:06:33'),(454,109,'pending','订单已创建',NULL,'2025-10-21 18:44:48'),(455,109,'processing','余额支付成功',NULL,'2025-10-21 18:44:50'),(456,101,'cancelled','订单已取消',NULL,'2025-10-21 18:45:25'),(457,110,'pending','订单已创建',NULL,'2025-10-21 22:02:59'),(458,110,'processing','余额支付成功',NULL,'2025-10-21 22:03:00'),(459,111,'pending','订单已创建',NULL,'2025-10-22 20:05:23'),(460,111,'processing','余额支付成功',NULL,'2025-10-22 20:05:24'),(461,112,'pending','订单已创建',NULL,'2025-10-23 19:46:54'),(462,112,'processing','余额支付成功',NULL,'2025-10-23 19:46:56'),(463,112,'shipped','已发货',NULL,'2025-10-23 19:47:32'),(464,100,'processing','支付成功',NULL,'2025-10-23 19:47:39'),(465,112,'in_transit','运输中',NULL,'2025-10-23 19:47:42'),(466,112,'delivered','已送达',NULL,'2025-10-23 19:48:08'),(467,65,'delivered','已送达',NULL,'2025-10-23 19:55:58'),(468,63,'delivered','已送达',NULL,'2025-10-23 19:56:01'),(469,105,'delivered','用户确认收货',NULL,'2025-10-23 19:56:06'),(470,113,'pending','订单已创建',NULL,'2025-10-23 19:57:04'),(471,113,'processing','支付成功',NULL,'2025-10-23 19:57:05'),(472,99,'processing','支付成功',NULL,'2025-10-23 19:57:15'),(473,114,'pending','订单已创建',NULL,'2025-10-25 17:42:39'),(474,114,'processing','支付成功',NULL,'2025-10-25 17:42:42'),(475,114,'shipped','已发货',NULL,'2025-10-25 17:43:58'),(476,114,'in_transit','运输中',NULL,'2025-10-25 17:44:05'),(477,114,'delivered','已送达',NULL,'2025-10-25 17:44:13');
/*!40000 ALTER TABLE `order_status_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_number` varchar(50) NOT NULL COMMENT '订单号',
  `user_id` int NOT NULL COMMENT '用户ID',
  `total_amount` decimal(10,2) NOT NULL COMMENT '订单总额',
  `shipping_fee` decimal(10,2) DEFAULT '0.00' COMMENT '运费',
  `discount_amount` decimal(10,2) DEFAULT '0.00' COMMENT '优惠金额',
  `status` enum('pending','processing','shipped','in_transit','delivered','cancelled') DEFAULT 'pending' COMMENT '订单状态',
  `payment_method` varchar(50) DEFAULT NULL COMMENT '支付方式',
  `delivery_method` varchar(50) DEFAULT NULL COMMENT '配送方式',
  `shipping_address` text COMMENT '收货地址',
  `tracking_number` varchar(50) DEFAULT NULL COMMENT '物流单号',
  `remark` text COMMENT '订单备注',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '下单时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `original_amount` decimal(10,2) DEFAULT '0.00' COMMENT '原始商品总价(未折扣)',
  `discount_rate` decimal(3,2) DEFAULT '1.00' COMMENT '会员折扣率',
  `membership_level` varchar(20) DEFAULT '普通会员' COMMENT '下单时的会员等级',
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_number` (`order_number`),
  KEY `idx_order_number` (`order_number`),
  KEY `idx_user` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_created` (`created_at`),
  KEY `idx_tracking_number` (`tracking_number`),
  KEY `idx_user_status` (`user_id`,`status`),
  KEY `idx_user_status_created` (`user_id`,`status`,`created_at`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=115 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='订单表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (63,'ORD1760884169296S9L2ET7HN',6,11.99,10.00,0.00,'delivered','wechat','express','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-19 22:29:29','2025-10-23 19:56:01',11.99,1.00,'普通会员'),(64,'ORD176088660196823F358N49',6,21.99,5.00,0.00,'delivered','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-19 23:10:01','2025-10-20 23:10:08',21.99,1.00,'普通会员'),(65,'ORD1760886746126P36S3VU7D',6,9.99,5.00,0.00,'delivered','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-19 23:12:26','2025-10-23 19:55:58',9.99,1.00,'普通会员'),(66,'ORD1760886747900A7YLULVRA',6,9.99,5.00,0.00,'delivered','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-19 23:12:27','2025-10-21 13:05:29',9.99,1.00,'普通会员'),(67,'ORD1760888461643F75G6MLRZ',6,9.99,5.00,0.00,'processing','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-19 23:41:01','2025-10-20 23:10:08',9.99,1.00,'普通会员'),(69,'ORD17608884647592ND0KJZR0',6,9.99,5.00,0.00,'delivered','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-19 23:41:04','2025-10-21 12:40:13',9.99,1.00,'普通会员'),(70,'ORD1760930933819IGOP1VB1Q',6,20.99,8.00,0.00,'processing','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-20 11:28:53','2025-10-20 23:10:08',20.99,1.00,'普通会员'),(71,'ORD1760969375856BF54Y8PXN',6,24.99,8.00,0.00,'processing','alipay','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-20 22:09:35','2025-10-20 23:10:08',24.99,1.00,'普通会员'),(72,'ORD1760971993733L911UQFM3',6,37.99,8.00,0.00,'processing','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-20 22:53:13','2025-10-20 23:10:08',37.99,1.00,'普通会员'),(73,'ORD17609731359144HBVBSHXI',6,20.99,8.00,0.00,'processing','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-20 23:12:15','2025-10-20 23:12:19',12.99,0.85,'钻石会员'),(74,'ORD17609756437760SVE95AHK',6,20.99,8.00,0.00,'pending','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-20 23:54:03','2025-10-20 23:54:03',12.99,0.85,'钻石会员'),(75,'ORD1760975729398IWLOEVKJF',6,20.99,8.00,0.00,'pending','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-20 23:55:29','2025-10-20 23:55:29',12.99,0.85,'钻石会员'),(77,'ORD1760975986654M9DF0CHT2',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-20 23:59:46','2025-10-20 23:59:47',12.99,0.85,'钻石会员'),(78,'ORD1760975992430DBGWEMNUQ',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-20 23:59:52','2025-10-20 23:59:53',12.99,0.85,'钻石会员'),(79,'ORD17609760016335JPMI6WBM',6,25.99,13.00,0.00,'processing','balance','express','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:00:01','2025-10-21 00:00:02',12.99,0.85,'钻石会员'),(80,'ORD1760976008633FJFGR2ZPV',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:00:08','2025-10-21 00:00:09',12.99,0.85,'钻石会员'),(81,'ORD176097603283904OMWK1QB',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:00:32','2025-10-21 00:00:33',12.99,0.85,'钻石会员'),(82,'ORD1760976036692DYFETNOYW',6,20.99,8.00,0.00,'processing','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:00:36','2025-10-21 00:00:38',12.99,0.85,'钻石会员'),(83,'ORD1760976042165GS45ORH5E',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:00:42','2025-10-21 00:00:42',12.99,0.85,'钻石会员'),(84,'ORD1760976066322CXUJLG90B',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:01:06','2025-10-21 00:01:07',12.99,0.85,'钻石会员'),(85,'ORD176097611012730J2OTUT0',6,29.99,13.00,0.00,'processing','balance','express','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:01:50','2025-10-21 00:01:51',16.99,0.85,'钻石会员'),(86,'ORD1760976367193U8XZ9I356',6,12.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:06:07','2025-10-21 00:06:09',4.99,0.85,'钻石会员'),(87,'ORD17609784450903AL4VUG4J',6,12.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 00:40:45','2025-10-21 00:40:45',4.99,0.85,'钻石会员'),(88,'ORD1761008408715TU27XKBNZ',6,12.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 09:00:08','2025-10-21 09:00:09',4.99,0.85,'钻石会员'),(89,'ORD17610084709010U05Y9LXZ',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 09:01:10','2025-10-21 09:01:55',12.99,0.85,'钻石会员'),(90,'ORD1761008721200UTEVO3M6Y',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 09:05:21','2025-10-21 09:05:37',12.99,0.85,'钻石会员'),(91,'ORD1761008808567YEOJ8YSHB',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 09:06:48','2025-10-21 13:36:53',12.99,0.85,'钻石会员'),(92,'ORD1761008977732S7L0OS191',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 09:09:37','2025-10-21 13:36:47',12.99,0.85,'钻石会员'),(93,'ORD17610089830639HN02ZBRC',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 09:09:43','2025-10-21 09:09:48',12.99,0.85,'钻石会员'),(94,'ORD17610215903353NCD3OWVM',6,12.99,8.00,0.00,'shipped','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 12:39:50','2025-10-21 13:37:04',4.99,0.85,'钻石会员'),(95,'ORD176102310406998J2W14PW',6,20.99,8.00,0.00,'delivered','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 13:05:04','2025-10-21 13:37:13',12.99,0.85,'钻石会员'),(96,'ORD17610299023351NDOTHT2Y',6,24.99,8.00,0.00,'pending','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 14:58:22','2025-10-21 14:58:22',16.99,0.85,'钻石会员'),(97,'ORD1761030221533C23N8Z9ZF',6,37.99,8.00,0.00,'shipped','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 15:03:41','2025-10-21 15:14:17',29.99,0.85,'钻石会员'),(98,'ORD17610310225098EPQD6RXD',6,37.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 15:17:02','2025-10-21 15:17:03',29.99,0.85,'钻石会员'),(99,'ORD1761033945171N66GI2OPY',6,18.99,8.00,0.00,'processing','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 16:05:45','2025-10-23 19:57:15',10.99,0.85,'钻石会员'),(100,'ORD1761034018284726P33SGJ',6,18.99,8.00,0.00,'processing','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 16:06:58','2025-10-23 19:47:39',10.99,0.85,'钻石会员'),(101,'ORD176103402517635QLYF73E',6,18.99,8.00,0.00,'cancelled','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 16:07:05','2025-10-21 18:45:25',10.99,0.85,'钻石会员'),(102,'ORD1761034046216QIIAJU49U',6,18.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 16:07:26','2025-10-21 18:06:06',10.99,0.85,'钻石会员'),(103,'ORD1761034111109B1RMT1FBQ',6,18.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 16:08:31','2025-10-21 16:08:32',10.99,0.85,'钻石会员'),(104,'ORD1761034119631EILMF01BY',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 16:08:39','2025-10-21 17:20:49',12.99,0.85,'钻石会员'),(105,'ORD1761034132401ZIOA1HIAS',6,20.99,8.00,0.00,'delivered','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 16:08:52','2025-10-23 19:56:06',12.99,0.85,'钻石会员'),(106,'ORD1761038444588W7TCU12QD',6,37.99,8.00,0.00,'delivered','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 17:20:44','2025-10-21 17:20:55',29.99,0.85,'钻石会员'),(107,'ORD1761041092504ZNLVNCUHS',6,24.99,8.00,0.00,'delivered','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 18:04:52','2025-10-21 18:06:14',16.99,0.85,'钻石会员'),(108,'ORD1761041192530PBQ4AVMD3',6,20.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 18:06:32','2025-10-21 18:06:33',12.99,0.85,'钻石会员'),(109,'ORD1761043488545FC8X2BVNL',6,12.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 18:44:48','2025-10-21 18:44:50',4.99,0.85,'钻石会员'),(110,'ORD1761055379983HWF0OXW4Z',6,12.99,8.00,0.00,'processing','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-21 22:02:59','2025-10-21 22:03:00',4.99,0.85,'钻石会员'),(111,'ORD1761134723658XYT8SPLFD',6,37.99,8.00,0.00,'processing','balance','standard','{\"name\":\"12121212\",\"phone\":\"13132999845\",\"region\":\"河北省 秦皇岛市 北戴河区\",\"address\":\"121212\"}',NULL,'','2025-10-22 20:05:23','2025-10-22 20:05:24',29.99,0.85,'钻石会员'),(112,'ORD1761220014887GD22U6BWW',6,12.99,8.00,0.00,'delivered','balance','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-23 19:46:54','2025-10-23 19:48:08',4.99,0.85,'钻石会员'),(113,'ORD1761220624176C8IVC0T4D',6,30.98,13.00,0.00,'cancelled','alipay','express','{\"name\":\"12121212\",\"phone\":\"13132999845\",\"region\":\"河北省 秦皇岛市 北戴河区\",\"address\":\"121212\"}',NULL,'','2025-10-23 19:57:04','2025-10-24 00:15:16',17.98,0.85,'钻石会员'),(114,'ORD1761385359567DER8ZG0TR',6,20.99,8.00,0.00,'delivered','wechat','standard','{\"name\":\"黄小明\",\"phone\":\"13132999845\",\"region\":\"广西壮族自治区 崇左市 江州区\",\"address\":\"广西理工职业技术学院\"}',NULL,'','2025-10-25 17:42:39','2025-10-25 17:44:13',12.99,0.85,'钻石会员');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` int NOT NULL AUTO_INCREMENT,
  `category_id` int DEFAULT NULL COMMENT '分类ID',
  `name` varchar(100) NOT NULL COMMENT '商品名称',
  `name_en` varchar(100) DEFAULT NULL COMMENT '英文名称',
  `description` text COMMENT '商品描述',
  `price` decimal(10,2) NOT NULL COMMENT '当前价格',
  `original_price` decimal(10,2) DEFAULT NULL COMMENT '原价',
  `unit` varchar(20) DEFAULT NULL COMMENT '单位',
  `weight` varchar(50) DEFAULT NULL COMMENT '重量/规格',
  `stock` int DEFAULT '0' COMMENT '库存数量',
  `image_url` varchar(255) DEFAULT NULL COMMENT '商品图片',
  `rating` decimal(3,2) DEFAULT '0.00' COMMENT '评分',
  `review_count` int DEFAULT '0' COMMENT '评价数',
  `is_new` tinyint(1) DEFAULT '0' COMMENT '是否新品',
  `is_discount` tinyint(1) DEFAULT '0' COMMENT '是否促销',
  `discount_rate` varchar(10) DEFAULT NULL COMMENT '折扣率',
  `sales_count` int DEFAULT '0' COMMENT '销量',
  `status` varchar(20) DEFAULT 'active' COMMENT '商品状态：active-上架，inactive-下架',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_category` (`category_id`),
  KEY `idx_price` (`price`),
  KEY `idx_rating` (`rating`),
  KEY `idx_new` (`is_new`),
  KEY `idx_discount` (`is_discount`),
  KEY `idx_sales_count` (`sales_count`),
  KEY `idx_status` (`status`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=210 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='商品表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,1,'有机加拉苹果','Organic Gala Apples','我们的有机加拉苹果香脆、甜美，非常适合零食或烘焙。这些苹果在没有杀虫剂或合成肥料的情况下种植，是您家人健康美味的选择。',3.99,4.99,'/磅','1.5磅',9996,'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400&h=400&fit=crop',4.80,125,0,1,'20%',431,'active','2025-10-17 13:21:27','2025-10-19 10:48:11'),(2,1,'新鲜香蕉','Fresh Bananas','香甜成熟的香蕉，富含钾元素，适合全家人食用',1.99,NULL,'/磅','1磅',196,'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400&h=400&fit=crop',4.50,89,0,0,NULL,460,'active','2025-10-17 13:21:27','2025-10-19 22:29:29'),(3,1,'红富士苹果','Red Fuji Apples','脆甜多汁的红富士苹果，口感极佳',4.99,5.99,'/公斤','2公斤',108,'https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop',5.00,5,1,1,'17%',609,'active','2025-10-17 13:21:27','2025-10-26 19:21:57'),(4,1,'进口奇异果','Kiwi Fruit','新西兰进口绿心奇异果，维C含量丰富',6.99,NULL,'/盒','12个装',80,'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400&h=400&fit=crop',4.60,156,1,0,NULL,289,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(5,1,'智利车厘子','Chilean Cherries','进口大樱桃，香甜可口，果肉饱满',29.99,39.99,'/斤','500克',48,'https://images.unsplash.com/photo-1559181567-c3190ca9959b?w=400&h=400&fit=crop',5.00,3,1,1,'25%',424,'active','2025-10-17 13:21:27','2025-10-22 20:05:23'),(6,1,'新鲜葡萄','Fresh Grapes','新鲜葡萄，颗粒饱满，甜度高',8.99,NULL,'/斤','500克',120,'https://tse2-mm.cn.bing.net/th/id/OIP-C.ES6oQkpEAas-F5R8qCjiFwHaHa?w=202&h=202&c=7&r=0&o=7&pid=1.7&rm=3',4.50,89,0,0,NULL,178,'active','2025-10-17 13:21:27','2025-10-27 09:54:41'),(7,1,'海南芒果','Hainan Mango','海南金煌芒果，香甜软糯，果肉金黄',12.99,15.99,'/斤','3斤装',56,'https://images.unsplash.com/photo-1553279768-865429fa0078?w=400&h=400&fit=crop',5.00,1,1,1,'19%',379,'active','2025-10-17 13:21:27','2025-10-26 19:21:57'),(8,1,'新鲜草莓','Fresh Strawberries','本地当季草莓，新鲜采摘，香甜多汁',22.99,29.87,'/盒','500克',112,'https://images.unsplash.com/photo-1464454709131-ffd692591ee5?w=400&h=400&fit=crop',4.80,356,1,1,'26%',497,'active','2025-10-17 13:21:27','2025-10-26 19:21:57'),(9,1,'新鲜蓝莓','Fresh Blueberries','进口蓝莓，颗粒饱满，酸甜适中',19.99,NULL,'/盒','125克',150,'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?w=400&h=400&fit=crop',4.70,189,1,0,NULL,345,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(10,1,'新疆哈密瓜','Xinjiang Hami Melon','新疆特产哈密瓜，香甜爽脆',15.99,18.99,'/个','2-3斤',80,'https://tse3-mm.cn.bing.net/th/id/OIP-C.YQiByWvbOiGyOVivkdzMlQHaHa?w=192&h=192&c=7&r=0&o=7&pid=1.7&rm=3',4.80,267,0,1,'16%',456,'active','2025-10-17 13:21:27','2025-10-27 09:54:16'),(11,1,'新鲜西瓜','Fresh Watermelon','清甜多汁的西瓜，夏日解暑必备',13.99,NULL,'/个','8-10斤',100,'https://tse4-mm.cn.bing.net/th/id/OIP-C.laInjtx7Yq0zD9bDQwR71wHaHa?w=182&h=182&c=7&r=0&o=7&pid=1.7&rm=3',4.60,198,0,0,NULL,289,'active','2025-10-17 13:21:27','2025-10-27 09:54:04'),(12,1,'台湾凤梨','Taiwan Pineapple','台湾金钻凤梨，香甜无酸，不用泡盐水',16.99,19.99,'/个','1.5斤',81,'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=400&h=400&fit=crop',5.00,2,1,1,'15%',576,'active','2025-10-17 13:21:27','2025-10-21 18:06:23'),(13,1,'新鲜石榴','Fresh Pomegranate','云南蒙自石榴，粒大饱满，汁多味甜',13.99,NULL,'/斤','3斤装',100,'https://images.unsplash.com/photo-1541345126429-21c911a7c814?w=400&h=400&fit=crop',4.60,198,0,0,NULL,289,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(14,1,'新鲜柑橘','Fresh Mandarin','四川不知火柑橘，果肉饱满，甜度高',11.99,14.99,'/斤','5斤装',150,'https://images.unsplash.com/photo-1547514701-42782101795e?w=400&h=400&fit=crop',4.70,234,0,1,'20%',378,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(15,1,'新鲜水蜜桃','Fresh Peaches','香甜多汁的水蜜桃，果肉细腻',18.99,22.12,'/斤','3斤装',80,'https://tse3-mm.cn.bing.net/th/id/OIP-C.yxarWYJEJSpXgWnIuqyYqAHaLH?w=131&h=197&c=7&r=0&o=7&pid=1.7&rm=3',4.80,267,1,1,'24%',345,'active','2025-10-17 13:21:27','2025-10-27 09:53:44'),(16,2,'有机菠菜','Organic Spinach','新鲜有机菠菜，营养丰富，适合炒菜或做沙拉',3.49,NULL,'/束','1束',50,'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=400&h=400&fit=crop',4.70,56,1,0,NULL,234,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(17,2,'新鲜西红柿','Fresh Tomato','自然成熟，沙甜多汁的西红柿',3.99,NULL,'/斤','500克',200,'https://tse4-mm.cn.bing.net/th/id/OIP-C.YTs-53rI78W-8whenvDU2wHaFi?w=259&h=194&c=7&r=0&o=7&pid=1.7&rm=3',4.60,167,0,0,NULL,423,'active','2025-10-17 13:21:27','2025-10-27 11:38:58'),(18,2,'有机生菜','Organic Lettuce','水培生菜，清脆爽口，无农药残留',5.99,6.86,'/颗','1颗',100,'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400&h=400&fit=crop',4.80,145,1,1,'26%',198,'active','2025-10-17 13:21:27','2025-10-26 19:21:57'),(19,2,'新鲜西兰花','Fresh Broccoli','营养丰富的西兰花，富含多种维生素',4.99,NULL,'/斤','500克',150,'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?w=400&h=400&fit=crop',4.70,98,0,0,NULL,267,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(20,2,'有机胡萝卜','Organic Carrot','脆甜可口的胡萝卜，富含胡萝卜素',2.99,NULL,'/斤','500克',180,'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=400&h=400&fit=crop',4.50,76,0,0,NULL,312,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(21,2,'新鲜黄瓜','Fresh Cucumber','水分充足，清脆爽口的黄瓜',3.49,NULL,'/斤','500克',160,'https://images.unsplash.com/photo-1604977042946-1eecc30f269e?w=400&h=400&fit=crop',4.60,123,0,0,NULL,289,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(22,2,'有机青菜','Organic Bok Choy','有机种植青菜，鲜嫩翠绿',4.99,NULL,'/斤','500克',180,'https://tse4-mm.cn.bing.net/th/id/OIP-C.Sz7jxo4qLZ9lEjO-bHT0HwHaHa?w=193&h=193&c=7&r=0&o=7&pid=1.7&rm=3',4.60,145,1,0,NULL,267,'active','2025-10-17 13:21:27','2025-10-27 11:38:40'),(23,2,'新鲜芹菜','Fresh Celery','本地芹菜，口感脆嫩，香味浓郁',3.99,NULL,'/斤','500克',200,'https://tse2-mm.cn.bing.net/th/id/OIP-C.s3Nq33ObRMCtJ7BDvJ1jjwAAAA?w=302&h=201&c=7&r=0&o=7&pid=1.7&rm=3',4.50,123,0,0,NULL,234,'active','2025-10-17 13:21:27','2025-10-27 11:38:28'),(24,2,'有机茄子','Organic Eggplant','有机紫茄子，肉质细腻，适合各种烹饪',5.49,NULL,'/斤','500克',120,'https://images.pexels.com/photos/7195275/pexels-photo-7195275.jpeg',4.70,167,0,0,NULL,198,'active','2025-10-17 13:21:27','2025-10-27 11:38:06'),(25,2,'新鲜豆角','Fresh Green Beans','嫩豆角，翠绿鲜嫩，口感爽脆',6.99,NULL,'/斤','500克',150,'https://tse3-mm.cn.bing.net/th/id/OIP-C.jPT8h5G3fFzkCSyiLDIvVQHaEJ?w=308&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.60,89,1,0,NULL,156,'active','2025-10-17 13:21:27','2025-10-27 11:37:18'),(26,2,'有机土豆','Organic Potatoes','有机土豆，口感粉糯，适合多种做法',3.49,4.48,'/斤','2斤装',250,'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=400&h=400&fit=crop',4.80,201,0,1,'35%',445,'active','2025-10-17 13:21:27','2025-10-26 19:21:57'),(27,2,'新鲜洋葱','Fresh Onions','紫皮洋葱，辛辣适中，营养丰富',2.99,NULL,'/斤','1斤',200,'https://images.unsplash.com/photo-1508747703725-719777637510?w=400&h=400&fit=crop',4.50,134,0,0,NULL,312,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(28,2,'有机大白菜','Organic Chinese Cabbage','有机大白菜，叶片厚实，口感鲜甜',4.49,NULL,'/颗','2斤',180,'https://tse2-mm.cn.bing.net/th/id/OIP-C.NiPyGHL1AuF8GQ5gRXn2UQHaE7?w=245&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,178,0,0,NULL,289,'active','2025-10-17 13:21:27','2025-10-27 11:37:04'),(29,2,'新鲜青椒','Fresh Green Peppers','新鲜青椒，肉厚多汁，适合炒菜',4.99,NULL,'/斤','500克',150,'https://images.unsplash.com/photo-1563565375-f3fdfdbefa83?w=400&h=400&fit=crop',4.60,112,0,0,NULL,234,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(30,3,'鲜榨橙汁','Fresh Orange Juice','100%鲜榨橙汁，无添加防腐剂',8.99,10.11,'/瓶','500ml',100,'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=400&h=400&fit=crop',4.80,189,1,1,'28%',245,'active','2025-10-17 13:21:27','2025-10-26 19:21:57'),(31,3,'西瓜汁','Watermelon Juice','冰爽西瓜汁，夏日解暑佳品',6.99,NULL,'/瓶','500ml',120,'https://images.unsplash.com/photo-1546548970-71785318a17b?w=400&h=400&fit=crop',4.70,156,0,0,NULL,198,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(32,3,'芒果汁','Mango Juice','纯正芒果汁，浓郁果香，口感细腻',9.99,12.79,'/瓶','500ml',100,'https://images.unsplash.com/photo-1623065422902-30a2d299bbe4?w=400&h=400&fit=crop',4.80,145,1,1,'37%',198,'active','2025-10-17 13:21:27','2025-10-26 19:21:57'),(33,3,'苹果汁','Apple Juice','100%鲜榨苹果汁，无糖无添加',7.99,NULL,'/瓶','500ml',118,'https://tse2-mm.cn.bing.net/th/id/OIP-C.dZHLyu_4R2CNS93SAelTgAHaFf?w=227&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,167,0,0,NULL,225,'active','2025-10-17 13:21:27','2025-10-27 11:57:00'),(34,3,'葡萄汁','Grape Juice','新鲜葡萄榨汁，富含花青素',10.99,NULL,'/瓶','500ml',76,'https://tse3-mm.cn.bing.net/th/id/OIP-C.0V9wkG1Y88B77c2WRrh3agHaC9?w=331&h=140&c=7&r=0&o=7&pid=1.7&rm=3',4.60,123,1,0,NULL,171,'active','2025-10-17 13:21:27','2025-10-27 11:56:41'),(35,3,'混合果蔬汁','Mixed Juice','多种水果蔬菜混合，营养均衡',12.99,15.57,'/瓶','500ml',86,'https://tse1-mm.cn.bing.net/th/id/OIP-C._R9s-Ic_KtiwJ4p5Hs5S0AHaEy?w=291&h=188&c=7&r=0&o=7&pid=1.7&rm=3',4.80,189,1,1,'28%',238,'active','2025-10-17 13:21:27','2025-10-27 11:56:08'),(36,4,'有机羽衣甘蓝','Organic Kale','超级食物羽衣甘蓝，营养价值极高',9.99,12.99,'/束','1束',60,'https://tse1-mm.cn.bing.net/th/id/OIP-C.8kGwqRDvFqyLsaKuStIRVAHaE7?w=279&h=186&c=7&r=0&o=7&pid=1.7&rm=3',4.60,87,1,1,'23%',134,'active','2025-10-17 13:21:27','2025-10-27 12:09:48'),(37,4,'有机西兰花苗','Organic Broccoli Sprouts','营养丰富的芽苗菜，富含抗氧化物',7.99,NULL,'/盒','100克',80,'https://images.unsplash.com/photo-1628773822503-930a7eaecf80?w=400&h=400&fit=crop',4.70,92,1,0,NULL,156,'active','2025-10-17 13:21:27','2025-10-17 13:21:27'),(38,4,'有机芝麻菜','Organic Arugula','意大利芝麻菜，略带坚果味，适合沙拉',8.99,NULL,'/盒','150克',60,'https://tse1-mm.cn.bing.net/th/id/OIP-C.HuRvs6a06w947hFgozx4AAHaIx?w=146&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,98,1,0,NULL,145,'active','2025-10-17 13:21:27','2025-10-27 12:09:27'),(39,4,'有机甜菜','Organic Beets','有机红甜菜，富含膳食纤维和矿物质',11.99,NULL,'/斤','500克',70,'https://tse1-mm.cn.bing.net/th/id/OIP-C.YLhMKgVangSLu7ubyV_jTAHaE7?w=296&h=197&c=7&r=0&o=7&pid=1.7&rm=3',4.60,87,1,0,NULL,123,'active','2025-10-17 13:21:27','2025-10-27 12:09:16'),(40,4,'有机豌豆苗','Organic Pea Shoots','嫩豌豆苗，口感清甜，营养丰富',6.99,9.54,'/盒','100克',100,'https://tse2-mm.cn.bing.net/th/id/OIP-C.sJD6EYjXwPyayYkvckxbpAHaE7?w=263&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,134,1,1,'23%',178,'active','2025-10-17 13:21:27','2025-10-27 12:09:04'),(41,4,'有机紫甘蓝','Organic Purple Cabbage','有机紫甘蓝，富含花青素，营养价值高',7.99,NULL,'/颗','1颗',83,'https://tse3-mm.cn.bing.net/th/id/OIP-C.SyNbi9PD8LdvjXSMWNaPBwHaE7?w=279&h=185&c=7&r=0&o=7&pid=1.7&rm=3',4.70,123,1,0,NULL,167,'active','2025-10-17 13:21:27','2025-10-27 12:08:46'),(43,2,'新鲜大蒜','Fresh Garlic','优质紫皮大蒜，味道浓郁，辛辣爽口。富含大蒜素，具有杀菌消炎功效，是各种菜肴的必备调料。',9.99,10.99,'斤','500克',200,'https://tse3-mm.cn.bing.net/th/id/OIP-C.K3ANOo6295G-ZadxdOweUgHaFj?w=237&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,156,1,1,'10%',89,'active','2025-10-26 17:20:48','2025-10-27 11:36:49'),(44,2,'新鲜生姜','Fresh Ginger','老姜，味道辛辣，驱寒暖胃。富含姜辣素，烹饪调味必备，可炒菜、煲汤、泡茶。',7.99,NULL,'斤','500克',180,'https://tse2-mm.cn.bing.net/th/id/OIP-C.bkfeTGnD7l7rP_F1WQ1kaAAAAA?w=201&h=201&c=7&r=0&o=7&pid=1.7&rm=3',4.60,142,1,0,NULL,76,'active','2025-10-26 17:20:48','2025-10-27 11:36:39'),(45,2,'新鲜香菜','Coriander','叶片翠绿，香味浓郁。调味必备，适合做汤、凉拌、火锅配菜，提鲜增香。',3.99,4.49,'两','100克',150,'https://picsum.photos/seed/coriander44/400/400',4.80,198,1,1,'11%',112,'active','2025-10-26 17:20:48','2025-10-26 17:20:48'),(46,2,'新鲜小葱','Green Onion','葱香浓郁，葱白和葱叶都可食用。调味必备，适合炒菜、煲汤、拌面、做葱花。',3.99,NULL,'把','250克',165,'https://tse1-mm.cn.bing.net/th/id/OIP-C.VA8qO8VWwkX4SzoKFptTxQHaE8?w=268&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,134,1,0,NULL,82,'active','2025-10-26 17:20:48','2025-10-27 11:36:05'),(47,2,'小米椒','Chili Pepper','辣度极高的小米椒，色泽鲜红。适合川菜、湘菜烹饪，也可做泡椒、辣椒油。',12.99,14.49,'斤','500克',95,'https://tse3-mm.cn.bing.net/th/id/OIP-C.6SK60Zmv0sk5_2lEBRSiGAHaE8?w=263&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.50,87,0,1,'15%',54,'active','2025-10-26 17:20:48','2025-10-27 11:35:52'),(48,2,'二荆条辣椒','Erjingtiao Chili','四川特产辣椒，色泽红亮，辣而不燥。川菜必备，适合炒菜、做辣椒油、火锅底料。',8.99,NULL,'斤','500克',120,'https://tse4-mm.cn.bing.net/th/id/OIP-C.oHO1_kZ1UmACrx02ie3LsgHaHa?w=191&h=191&c=7&r=0&o=7&pid=1.7&rm=3',4.60,96,0,0,NULL,62,'active','2025-10-26 17:20:48','2025-10-27 11:35:40'),(49,2,'鲜香菇','Shiitake Mushroom','肉质肥厚，香味浓郁。富含多种氨基酸和维生素，适合炒菜、煲汤、火锅，营养美味。',12.99,14.49,'斤','500克',145,'https://tse2-mm.cn.bing.net/th/id/OIP-C.wwdDzoW1Xrouxp8FxG6bjQHaHa?w=189&h=189&c=7&r=0&o=7&pid=1.7&rm=3',4.90,234,1,1,'12%',156,'active','2025-10-26 17:20:48','2025-10-27 11:35:21'),(50,2,'金针菇','Enoki Mushroom','菌体细长洁白，口感脆嫩。火锅必备食材，也适合凉拌、炒菜，富含膳食纤维。',5.99,6.99,'包','200克',200,'https://tse1-mm.cn.bing.net/th/id/OIP-C.wMV27ptzR5Mcl-y36Mu1ngHaE7?w=280&h=186&c=7&r=0&o=7&pid=1.7&rm=3',4.80,287,1,1,'17%',178,'active','2025-10-26 17:20:48','2025-10-27 11:35:14'),(51,2,'杏鲍菇','King Oyster Mushroom','菌柄粗壮，肉质细嫩，口感类似鲍鱼。适合炒菜、烧烤、火锅，营养丰富。',8.99,NULL,'斤','500克',130,'https://tse2-mm.cn.bing.net/th/id/OIP-C.Hpm9KbtzEhIHNA_2ap-ajQHaE8?w=269&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,176,1,0,NULL,98,'active','2025-10-26 17:20:48','2025-10-27 11:35:07'),(52,2,'平菇','Oyster Mushroom','价格实惠，口感鲜美。菌盖扁平，肉质软滑，适合炒菜、做汤，家常菜品。',6.99,7.99,'斤','500克',155,'https://tse2-mm.cn.bing.net/th/id/OIP-C.ZIgYE9mmD7orkulBYKWFMwHaE7?w=285&h=190&c=7&r=0&o=7&pid=1.7&rm=3',4.60,145,0,1,'14%',72,'active','2025-10-26 17:20:48','2025-10-27 11:34:59'),(53,2,'白蘑菇','White Mushroom','洁白圆润，口感细腻。西餐常用食材，适合煎、烤、炒，也可做披萨、意面配料。',9.99,NULL,'盒','250克',110,'https://tse4-mm.cn.bing.net/th/id/OIP-C.XvktOsJF89zK1qJJzJIqaAHaHa?w=183&h=183&c=7&r=0&o=7&pid=1.7&rm=3',4.70,132,0,0,NULL,86,'active','2025-10-26 17:20:48','2025-10-27 11:34:48'),(54,2,'蟹味菇','Crab Mushroom','味道鲜美，口感滑嫩，带有独特的蟹香味。适合火锅、炒菜、煲汤，营养价值高。',7.99,8.99,'盒','200克',125,'https://tse1-mm.cn.bing.net/th/id/OIP-C.8-WnmiU3YqJ7FzYiGE_kyAHaFj?w=226&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,164,1,1,'13%',94,'active','2025-10-26 17:20:48','2025-10-27 11:34:39'),(55,2,'茶树菇','Tea Tree Mushroom','菌柄修长，香味独特。煲汤佳品，也适合干锅、炒菜，具有滋补养生功效。',13.99,NULL,'斤','500克',90,'https://tse3-mm.cn.bing.net/th/id/OIP-C.lso_Y1a-29mBV4ITM_OowgHaHa?w=172&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,118,0,0,NULL,68,'active','2025-10-26 17:20:48','2025-10-27 11:34:31'),(56,3,'柠檬汁','Lemon Juice','新鲜柠檬鲜榨，富含维生素C。清新酸爽，提神醒脑，可直接饮用或加入温水、蜂蜜。',8.99,9.99,'瓶','500ml',150,'https://ts1.tc.mm.bing.net/th/id/R-C.1b878202ac417f6e3727a5a623f3184d?rik=%2bxz1YMx0jwJXdw&riu=http%3a%2f%2fp3.qhimg.com%2ft01f2a90bc6a76a1866.jpg&ehk=fuRULQytBaAFqSNgHrvyhR4aMhQyEW8CxHKNazG76qw%3d&risl=&pid=ImgRaw&r=0',4.70,198,1,1,'11%',124,'active','2025-10-26 17:20:48','2025-10-27 11:55:48'),(57,3,'番茄汁','Tomato Juice','新鲜番茄榨汁，富含番茄红素和维生素C。酸甜可口，有助于抗氧化和美容养颜。',9.99,11.49,'瓶','500ml',135,'https://tse2-mm.cn.bing.net/th/id/OIP-C.SonfRmVNKGwvBpQgIDBHuwHaHa?w=186&h=186&c=7&r=0&o=7&pid=1.7&rm=3',4.80,213,1,1,'15%',142,'active','2025-10-26 17:20:48','2025-10-27 11:55:29'),(58,3,'草莓汁','Strawberry Juice','精选新鲜草莓鲜榨，颜色粉嫩，口感香甜。富含维生素C和花青素，美容养颜佳品。',13.99,17.55,'瓶','500ml',112,'https://tse4-mm.cn.bing.net/th/id/OIP-C.Sq61wfNZ6X4xnyTxcb5BiwHaIZ?w=172&h=196&c=7&r=0&o=7&pid=1.7&rm=3',4.90,267,1,1,'37%',189,'active','2025-10-26 17:20:48','2025-10-27 11:55:20'),(59,3,'蓝莓汁','Blueberry Juice','优质蓝莓鲜榨，富含花青素和抗氧化物质。酸甜适中，有助于保护眼睛和延缓衰老。',15.99,17.99,'瓶','500ml',98,'https://tse4-mm.cn.bing.net/th/id/OIP-C.8xzmrRoe8RGEQ4G_zQ5oTQHaE7?w=283&h=188&c=7&r=0&o=7&pid=1.7&rm=3',4.80,234,1,1,'13%',156,'active','2025-10-26 17:20:48','2025-10-27 11:55:10'),(60,3,'猕猴桃汁','Kiwi Juice','新鲜猕猴桃鲜榨，维生素C含量超高。口感酸甜，有助于促进消化和增强免疫力。',11.99,NULL,'瓶','500ml',105,'https://tse4-mm.cn.bing.net/th/id/OIP-C.IeGziMYs7UFPNEbIgMdbSgHaLG?w=126&h=187&c=7&r=0&o=7&pid=1.7&rm=3',4.70,187,1,0,NULL,118,'active','2025-10-26 17:20:48','2025-10-27 11:55:01'),(61,3,'火龙果汁','Dragon Fruit Juice','红心火龙果鲜榨，颜色鲜艳，口感清甜。富含膳食纤维和花青素，有助于美容排毒。',10.99,11.99,'瓶','500ml',118,'https://tse2-mm.cn.bing.net/th/id/OIP-C.9xAc_C61m4RLxqYmLUMiQAAAAA?w=304&h=203&c=7&r=0&o=7&pid=1.7&rm=3',4.60,156,0,1,'9%',92,'active','2025-10-26 17:20:48','2025-10-27 11:54:39'),(62,3,'水蜜桃汁','Peach Juice','新鲜水蜜桃鲜榨，香甜可口，果香浓郁。富含维生素和矿物质，口感细腻柔滑。',12.99,NULL,'瓶','500ml',95,'https://tse2-mm.cn.bing.net/th/id/OIP-C.tvccXK-y2FOt8oQcvy1B4wHaE7?w=297&h=197&c=7&r=0&o=7&pid=1.7&rm=3',4.70,174,0,0,NULL,108,'active','2025-10-26 17:20:48','2025-10-27 11:54:28'),(63,3,'石榴汁','Pomegranate Juice','新鲜石榴榨汁，富含维生素C和多酚类抗氧化物质。口感醇厚，有助于美容养颜和增强体质。',14.99,16.99,'瓶','500ml',88,'https://tse1-mm.cn.bing.net/th/id/OIP-C.DMXcsJy5m_0Cp94Hles4rAHaE0?w=292&h=190&c=7&r=0&o=7&pid=1.7&rm=3',4.80,198,1,1,'14%',134,'active','2025-10-26 17:20:48','2025-10-27 11:42:29'),(64,3,'百香果汁','Passion Fruit Juice','百香果鲜榨，香味独特，酸甜开胃。富含维生素和有机酸，可促进消化，提神醒脑。',11.99,NULL,'瓶','500ml',102,'https://tse2-mm.cn.bing.net/th/id/OIP-C.fXrqrLaLMJmBSFIq1SBh1QHaHa?w=194&h=194&c=7&r=0&o=7&pid=1.7&rm=3',4.70,167,1,0,NULL,96,'active','2025-10-26 17:20:48','2025-10-27 11:42:18'),(65,3,'胡萝卜汁','Carrot Juice','新鲜胡萝卜鲜榨，富含β-胡萝卜素和维生素A。口感清甜，有助于保护视力和增强免疫力。',10.99,11.99,'瓶','500ml',125,'https://tse2-mm.cn.bing.net/th/id/OIP-C.M4u4YqCzmdQ17QBFM-jQ8wHaLH?w=127&h=189&c=7&r=0&o=7&pid=1.7&rm=3',4.60,143,0,1,'9%',84,'active','2025-10-26 17:20:48','2025-10-27 11:42:02'),(66,4,'有机番茄','Organic Tomato','有机种植番茄，无农药化肥。果实饱满多汁，酸甜适中，可生食、炒菜、做汤。',9.99,11.99,'斤','500克',140,'https://tse2-mm.cn.bing.net/th/id/OIP-C.4Sxs7-CetnB8AytwyLUsFgAAAA?w=271&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.90,256,1,1,'10%',178,'active','2025-10-26 17:20:48','2025-10-27 12:08:33'),(67,4,'有机黄瓜','Organic Cucumber','有机栽培黄瓜，清脆爽口。口感鲜嫩，水分充足，可凉拌、炒食、腌制，营养健康。',8.99,10.99,'斤','500克',132,'https://tse3-mm.cn.bing.net/th/id/OIP-C._EO4O_EYrncDObWgCS7QrAHaE8?w=298&h=199&c=7&r=0&o=7&pid=1.7&rm=3',4.80,234,1,1,'12%',156,'active','2025-10-26 17:20:48','2025-10-27 12:07:55'),(68,4,'有机生菜','Organic Lettuce','有机种植生菜，叶片脆嫩。沙拉必备，也可炒食、煮汤，富含维生素和膳食纤维。',7.99,NULL,'颗','400克',118,'https://tse3-mm.cn.bing.net/th/id/OIP-C.SCtckQg08-Q9nh_YfRDdEAHaE7?w=294&h=197&c=7&r=0&o=7&pid=1.7&rm=3',4.70,198,1,0,NULL,124,'active','2025-10-26 17:20:48','2025-10-27 12:07:42'),(69,4,'有机玉米','Organic Corn','有机栽培玉米，非转基因。颗粒饱满，香甜软糯，可蒸煮、烧烤、煲汤，营养丰富。',12.99,14.99,'根','1根',95,'https://tse4-mm.cn.bing.net/th/id/OIP-C.r9Bg6MRQ08KtiiY0lbq82wHaDt?w=287&h=175&c=7&r=0&o=7&pid=1.7&rm=3',4.80,212,0,1,'15%',142,'active','2025-10-26 17:20:48','2025-10-27 12:07:23'),(70,4,'有机蘑菇','Organic Mushroom','有机培育蘑菇，肉质细嫩，香味浓郁。适合炒菜、煲汤、烧烤，营养价值高。',15.99,19.85,'斤','500克',78,'https://tse4-mm.cn.bing.net/th/id/OIP-C.06VERsbT43jw_b49HVoaNwHaE8?w=277&h=185&c=7&r=0&o=7&pid=1.7&rm=3',4.90,187,1,1,'16%',134,'active','2025-10-26 17:20:48','2025-10-27 12:06:42'),(71,4,'有机南瓜','Organic Pumpkin','有机种植南瓜，口感香甜粉糯。富含胡萝卜素和膳食纤维，可蒸、煮、炒、烤。',8.99,10.49,'斤','500克',105,'https://tse4-mm.cn.bing.net/th/id/OIP-C.VH71IpC6lxLUE1vywNaFPgHaLG?w=134&h=201&c=7&r=0&o=7&pid=1.7&rm=3',4.70,176,0,1,'17%',98,'active','2025-10-26 17:20:48','2025-10-27 12:06:29'),(72,4,'有机白萝卜','Organic Radish','有机栽培白萝卜，肉质细嫩，水分充足。可炖汤、炒食、凉拌，营养丰富，助消化。',6.99,NULL,'斤','500克',125,'https://tse1-mm.cn.bing.net/th/id/OIP-C.nGa3pyCOb_G6AsSvcEiskwHaEK?w=284&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.60,154,0,0,NULL,86,'active','2025-10-26 17:20:48','2025-10-27 12:06:12'),(73,4,'有机油麦菜','Organic Oilseed Lettuce','有机栽培油麦菜，叶片修长脆嫩。富含膳食纤维和维生素，清炒或凉拌都非常美味。',8.99,9.99,'斤','500克',112,'https://tse2-mm.cn.bing.net/th/id/OIP-C.RhZAXJ9ufybuh3_nLKSBCAAAAA?w=164&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,189,1,1,'11%',124,'active','2025-10-26 17:20:48','2025-10-27 12:06:01'),(74,4,'有机娃娃菜','Organic Baby Cabbage','有机种植娃娃菜，叶片嫩黄，口感清甜。火锅热销商品，也可清炒、蒸煮、做汤。',9.99,11.49,'斤','500克',98,'https://tse1-mm.cn.bing.net/th/id/OIP-C.hA4X6_bZy1C9DQMQd4mI-AHaEK?w=306&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.90,245,1,1,'15%',167,'active','2025-10-26 17:20:48','2025-10-27 12:05:41'),(75,2,'贝贝小南瓜','Baby Pumpkin','网红单品，小巧可爱。口感香甜粉糯，可整个蒸煮，营养丰富，老少皆宜。',6.99,7.99,'个','1个',145,'https://tse3-mm.cn.bing.net/th/id/OIP-C.96myKt2gLtiM-fAxkQj-MQHaHa?w=197&h=197&c=7&r=0&o=7&pid=1.7&rm=3',4.90,312,1,1,'14%',234,'active','2025-10-26 17:20:48','2025-10-27 11:34:22'),(76,2,'白萝卜','White Radish','基础菜品，肉质细嫩多汁。适合炖汤、炒食、凉拌、腌制，营养丰富，助消化。',2.49,2.99,'斤','500克',200,'https://tse2-mm.cn.bing.net/th/id/OIP-C.Y-lFdscwVql-2HZZ9sPl6gHaGI?w=240&h=199&c=7&r=0&o=7&pid=1.7&rm=3',4.70,267,1,1,'20%',156,'active','2025-10-26 17:20:48','2025-10-27 11:34:11'),(77,2,'铁棍山药','Chinese Yam','正宗铁棍山药，营养滋补。口感粉糯细腻，可蒸煮、炖汤、炒食，补脾养胃。',8.99,NULL,'斤','500克',88,'https://tse4-mm.cn.bing.net/th/id/OIP-C.ezHkaOYkO1QjipfjAj1xzwHaHa?w=186&h=186&c=7&r=0&o=7&pid=1.7&rm=3',4.80,198,1,0,NULL,142,'active','2025-10-26 17:20:48','2025-10-27 11:34:02'),(78,2,'鲜莲藕','Lotus Root','秋冬热销，洁白脆嫩。富含膳食纤维和维生素C，可凉拌、炒食、煲汤、做糖藕。',6.99,7.99,'斤','500克',135,'https://tse3-mm.cn.bing.net/th/id/OIP-C.v5uzTE-VwJucMPV5hFPs-wHaE8?w=265&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,234,1,1,'14%',167,'active','2025-10-26 17:20:48','2025-10-27 11:33:52'),(79,2,'甜玉米','Sweet Corn','颗粒饱满，香甜多汁。老少皆宜，可蒸煮、烧烤、煲汤，营养丰富，口感香甜。',5.99,6.99,'根','1根',165,'https://tse1-mm.cn.bing.net/th/id/OIP-C.weuDRSRvixjEC7GJPw_i3wHaE8?w=305&h=203&c=7&r=0&o=7&pid=1.7&rm=3',4.80,289,1,1,'17%',198,'active','2025-10-26 17:20:48','2025-10-27 11:33:39'),(80,2,'红薯','Sweet Potato','平价热销，香甜软糯。富含膳食纤维和胡萝卜素，可蒸、煮、烤，健康主食。',3.49,3.99,'斤','500克',195,'https://tse2-mm.cn.bing.net/th/id/OIP-C.E1d7H0I6zcJ9kLdDH97bEwHaEZ?w=301&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,312,1,1,'16%',234,'active','2025-10-26 17:20:48','2025-10-27 11:33:28'),(81,2,'紫薯','Purple Potato','健康食材，紫色诱人。富含花青素和膳食纤维，可蒸煮、做泥、烘焙，抗氧化。',4.99,NULL,'斤','500克',142,'https://tse4-mm.cn.bing.net/th/id/OIP-C.m8gijue4kzJQyDvVGJdEYAHaE7?w=268&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,245,1,0,NULL,178,'active','2025-10-26 17:20:48','2025-10-27 11:33:16'),(82,2,'娃娃菜','Baby Bok Choy','火锅必备，叶片嫩黄。口感清甜，易熟快煮，适合火锅、清炒、蒸煮、做汤。',4.99,5.49,'斤','500克',175,'https://tse4-mm.cn.bing.net/th/id/OIP-C.EvVDovGTCnTPfTPrUqrIvwHaE7?w=288&h=192&c=7&r=0&o=7&pid=1.7&rm=3',4.90,298,1,1,'10%',212,'active','2025-10-26 17:20:48','2025-10-27 11:33:08'),(83,2,'油麦菜','Lettuce Leaf','家常菜品，清脆爽口。叶片修长，口感脆嫩，适合清炒、蒜蓉炒、凉拌，营养健康。',3.99,4.49,'斤','500克',158,'https://tse3-mm.cn.bing.net/th/id/OIP-C.qcvKxtJVCALOTW2wZu9zKQHaHa?w=188&h=187&c=7&r=0&o=7&pid=1.7&rm=3',4.60,187,0,1,'13%',124,'active','2025-10-26 17:20:48','2025-10-27 11:32:43'),(84,2,'韭菜','Chinese Chives','常用食材，韭香浓郁。适合炒鸡蛋、包饺子、做韭菜盒子，营养丰富，温补肾阳。',4.49,NULL,'斤','500克',145,'https://tse4-mm.cn.bing.net/th/id/OIP-C.URmmZ7Gin5epWKPopu6-5wHaEd?w=310&h=186&c=7&r=0&o=7&pid=1.7&rm=3',4.70,234,0,0,NULL,156,'active','2025-10-26 17:20:48','2025-10-27 11:32:59'),(85,2,'茼蒿','Chrysanthemum Greens','火锅配菜，清香独特。叶片柔嫩，香味浓郁，适合火锅、清炒、做汤，营养丰富。',5.99,NULL,'斤','500克',132,'https://th.bing.com/th/id/OIP.tqmKjJQB9s5K9aXRV7UHagHaE3?w=284&h=186&c=7&r=0&o=7&pid=1.7&rm=3',4.70,198,1,0,NULL,134,'active','2025-10-26 17:20:48','2025-10-27 11:32:00'),(86,2,'小白菜','Baby Cabbage','基础菜品，叶片翠绿。口感鲜嫩，易煮熟透，适合清炒、做汤、下面条，家常必备。',3.49,3.99,'斤','500克',188,'https://picsum.photos/seed/babycabbage85/400/400',4.60,212,0,1,'14%',142,'active','2025-10-26 17:20:48','2025-10-26 17:20:48'),(87,1,'红心火龙果','Dragon Fruit','高颜值畅销品，果肉鲜红。富含花青素和维生素C，口感清甜，美容养颜佳品。',8.99,9.99,'斤','500克',125,'https://tse4-mm.cn.bing.net/th/id/OIP-C.8tNHkadCTV_5Jh3NFGnHdAHaFP?w=248&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,278,1,1,'11%',198,'active','2025-10-26 17:20:48','2025-10-27 09:53:24'),(88,1,'泰国金枕榴莲','Thai Durian','高端商品，果王之称。肉质细腻，香甜浓郁，营养丰富，被誉为\"水果之王\"。',49.99,68.35,'个','2-3kg',45,'https://tse2-mm.cn.bing.net/th/id/OIP-C.fyKb3DsC9me_PwYn3rlSgAHaFE?w=274&h=187&c=7&r=0&o=7&pid=1.7&rm=3',4.90,167,1,1,'31%',134,'active','2025-10-26 17:20:48','2025-10-27 09:53:12'),(89,1,'越南山竹','Mangosteen','热带水果后，果肉洁白。口感清甜多汁，富含维生素和矿物质，清凉解暑。',19.99,22.99,'斤','500克',68,'https://tse2-mm.cn.bing.net/th/id/OIP-C.xq6xsswb8sGm3DLli2bZ0wHaFB?w=235&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,198,1,1,'15%',156,'active','2025-10-26 17:20:48','2025-10-27 09:52:57'),(90,1,'广西百香果','Passion Fruit','可做饮品，香味独特。酸甜开胃，富含维生素C，可鲜食、泡水、做果汁。',12.99,14.99,'斤','500克',95,'https://tse1-mm.cn.bing.net/th/id/OIP-C.iEJf6i0hB98e_H7W5DSiFQHaHa?w=208&h=208&c=7&r=0&o=7&pid=1.7&rm=3',4.70,234,0,1,'15%',178,'active','2025-10-26 17:20:48','2025-10-27 09:52:48'),(91,1,'泰国龙眼','Longan','季节性商品，果肉晶莹。口感香甜，营养丰富，可鲜食、煮糖水、煲汤。',15.99,NULL,'斤','500克',78,'https://tse2-mm.cn.bing.net/th/id/OIP-C.UDbg4AAzmzRX3xmfODWlOQHaHa?w=194&h=194&c=7&r=0&o=7&pid=1.7&rm=3',4.60,156,0,0,NULL,112,'active','2025-10-26 17:20:48','2025-10-27 09:52:35'),(92,1,'福建蜜柚','Honey Pomelo','秋冬热销，果肉饱满。酸甜适中，多汁清爽，富含维生素C，助消化开胃。',9.99,11.99,'个','1-1.5kg',108,'https://picsum.photos/seed/honeypomelo91/400/400',4.80,245,1,1,'10%',189,'active','2025-10-26 17:20:48','2025-10-26 17:20:48'),(93,1,'新鲜柠檬','Fresh Lemon','全年适用，酸爽提神。富含维生素C，可泡水、做菜、调味，美白养颜。',5.99,6.99,'斤','500克',155,'https://tse2-mm.cn.bing.net/th/id/OIP-C.E4lTp-A-nBpFqhRiFVzR2AHaE6?w=274&h=181&c=7&r=0&o=7&pid=1.7&rm=3',4.70,312,1,1,'17%',234,'active','2025-10-26 17:20:48','2025-10-27 09:51:34'),(94,4,'有机牛油果','Organic Avocado','网红单品，营养之王。富含不饱和脂肪酸和维生素E，可做沙拉、三明治、奶昔。',39.99,44.99,'个','200-250g',52,'https://tse4-mm.cn.bing.net/th/id/OIP-C.q9OjJhNW-_Q0Ja9FbSnRSgHaNN?w=115&h=199&c=7&r=0&o=7&pid=1.7&rm=3',4.90,289,1,1,'12%',256,'active','2025-10-26 17:20:48','2025-10-27 12:05:01'),(95,4,'有机芦笋','Organic Asparagus','高端蔬菜，口感鲜嫩。富含叶酸和维生素K，可清炒、烧烤、做汤，营养价值高。',22.99,31.55,'斤','500克',45,'https://tse4-mm.cn.bing.net/th/id/OIP-C.qpUvJ6TPU6ScVl11MkxTGgHaE8?w=266&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,198,1,1,'39%',167,'active','2025-10-26 17:20:48','2025-10-27 12:04:49'),(96,4,'有机红薯','Organic Sweet Potato','健康主食，香甜软糯。有机种植，无化肥农药，可蒸煮、烤制，营养健康。',7.99,8.99,'斤','500克',118,'https://tse2-mm.cn.bing.net/th/id/OIP-C.4IHga7JH3ixZcs2C0wnceAHaE8?w=302&h=201&c=7&r=0&o=7&pid=1.7&rm=3',4.80,234,0,1,'13%',189,'active','2025-10-26 17:20:48','2025-10-27 12:04:35'),(97,4,'有机彩椒','Organic Bell Pepper','颜值高，色彩缤纷。富含维生素C和胡萝卜素，可生食、炒菜、做沙拉，清甜爽口。',16.99,18.99,'斤','500克',72,'https://tse2-mm.cn.bing.net/th/id/OIP-C.HbiTOL6jDs-05f8LzEKKagHaFj?w=251&h=189&c=7&r=0&o=7&pid=1.7&rm=3',4.70,176,1,1,'12%',134,'active','2025-10-26 17:20:48','2025-10-27 12:04:22'),(98,4,'有机秋葵','Organic Okra','健康蔬菜，营养丰富。富含膳食纤维和粘液蛋白，可清炒、白灼、凉拌，保护肠胃。',18.99,NULL,'斤','500克',58,'https://tse1-mm.cn.bing.net/th/id/OIP-C.UTx6Czpmw81SggQS5OfkxgHaE8?w=294&h=196&c=7&r=0&o=7&pid=1.7&rm=3',4.70,145,0,0,NULL,98,'active','2025-10-26 17:20:48','2025-10-27 12:04:11'),(100,1,'新疆库尔勒香梨','Korla Pear','香梨之王，皮薄肉嫩，汁多味甜，清香爽口。',8.99,NULL,'斤','500克',150,'https://tse3-mm.cn.bing.net/th/id/OIP-C.LyUc-NRO9nORxqgUCtf9QgHaE8?w=319&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,198,1,0,NULL,156,'active','2025-10-26 17:50:01','2025-10-27 09:50:25'),(101,1,'山东烟台大樱桃','Cherry','个大肉厚，酸甜可口，富含维生素C和花青素。',35.99,39.99,'斤','500克',60,'https://tse4-mm.cn.bing.net/th/id/OIP-C.9VLU_um_JfHS3KSlR0ojGAHaE8?w=268&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.90,312,1,1,'10%',267,'active','2025-10-26 17:50:01','2025-10-27 09:49:56'),(102,1,'海南金煌芒果','Mango','果肉细腻，香甜多汁，芒果香味浓郁，果核小。',12.99,14.99,'斤','500克',120,'https://tse1-mm.cn.bing.net/th/id/OIP-C.uo5XOSswB9G4uWTpRKJJsQHaHa?w=197&h=197&c=7&r=0&o=7&pid=1.7&rm=3',4.80,234,1,1,'15%',198,'active','2025-10-26 17:50:01','2025-10-27 09:49:45'),(103,1,'台湾凤梨释迦','Sugar Apple','口感绵密，香甜可口，营养价值高，被誉为\"果中之王\"。',28.99,39.00,'个','500-600克',45,'https://tse4-mm.cn.bing.net/th/id/OIP-C.8n2c0u73aCqOlSAiCJbzwAHaFZ?w=289&h=211&c=7&r=0&o=7&pid=1.7&rm=3',4.90,167,1,1,'27%',134,'active','2025-10-26 17:50:01','2025-10-27 09:49:33'),(104,1,'智利车厘子','Chilean Cherry','颗粒饱满，色泽鲜艳，口感甜脆，高端进口水果。',68.99,79.99,'斤','500克',35,'https://tse2-mm.cn.bing.net/th/id/OIP-C.A9afVNn0ZAmsMil0L4UZOwHaE8?w=268&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.90,412,1,1,'14%',345,'active','2025-10-26 17:50:01','2025-10-27 09:48:59'),(105,1,'新西兰奇异果','Kiwi Fruit','维C之王，酸甜适中，果肉翠绿，营养丰富。',15.99,NULL,'斤','500克',95,'https://tse1-mm.cn.bing.net/th/id/OIP-C.CU9yaCYpFxSvoAeOeVeZyQHaE8?w=294&h=196&c=7&r=0&o=7&pid=1.7&rm=3',4.70,234,1,0,NULL,189,'active','2025-10-26 17:50:01','2025-10-27 09:48:23'),(106,1,'菲律宾香蕉','Philippine Banana','香甜软糯，易消化，富含钾元素，老少皆宜。',4.99,5.99,'斤','500克',220,'https://tse3-mm.cn.bing.net/th/id/OIP-C.JS8f_DgtoQDAsgN2LGP5qgHaFg?w=260&h=193&c=7&r=0&o=7&pid=1.7&rm=3',4.60,456,0,1,'20%',387,'active','2025-10-26 17:50:01','2025-10-27 09:48:00'),(107,1,'美国加州橙','California Orange','果肉饱满，汁多味甜，富含维生素C，鲜榨果汁佳品。',9.99,NULL,'斤','500克',160,'https://tse2-mm.cn.bing.net/th/id/OIP-C.eicGQ63ADJoxcSX8gaorlQHaE7?w=285&h=190&c=7&r=0&o=7&pid=1.7&rm=3',4.80,298,1,0,NULL,234,'active','2025-10-26 17:50:01','2025-10-27 09:46:58'),(108,1,'南非西柚','Grapefruit','酸甜清爽，富含维生素，有助于美容养颜和减肥。',11.99,13.99,'斤','500克',85,'https://tse1-mm.cn.bing.net/th/id/OIP-C.oWple8i6S5y7Teits5ox4QHaE8?w=302&h=201&c=7&r=0&o=7&pid=1.7&rm=3',4.70,187,0,1,'17%',156,'active','2025-10-26 17:50:01','2025-10-27 09:46:45'),(115,1,'云南蓝莓','Blueberry','花青素之王，酸甜适中，保护视力，抗氧化。',29.99,39.41,'盒','125克',52,'https://images.pexels.com/photos/33601522/pexels-photo-33601522.jpeg',4.80,198,1,1,'19%',167,'active','2025-10-26 17:50:01','2025-10-27 09:43:03'),(117,1,'海南椰青','Coconut','天然椰汁，清甜可口，解渴消暑，营养丰富。',12.99,NULL,'个','1个',75,'https://a.vpimg2.com/upload/merchandise/pdc/593/742/288869740229742593/0/YYSG0041-3.jpg',4.80,245,1,0,NULL,198,'active','2025-10-26 17:50:01','2025-10-27 09:42:09'),(118,1,'台湾释迦果','Custard Apple','口感绵密，香甜浓郁，营养价值高，高端水果。',32.99,36.99,'斤','500克',38,'https://image.maigoo.com/upload/images/20230328/09281677511_640x426.jpg',4.90,156,1,1,'12%',134,'active','2025-10-26 17:50:01','2025-10-27 09:41:34'),(121,1,'陕西红提','Red Globe Grape','颗粒饱满，皮薄肉厚，香甜多汁，无籽易食。',13.99,NULL,'斤','500克',92,'https://so1.360tres.com/t0112d3719d4347e259.jpg',4.80,198,0,0,NULL,167,'active','2025-10-26 17:50:01','2025-10-27 09:39:44'),(122,1,'四川丑橘','Ugly Orange','外表丑陋，内在美味，皮薄肉嫩，化渣率高。',8.99,9.99,'斤','500克',125,'https://m.360buyimg.com/mobilecms/s750x750_jfs/t1/153538/8/19822/125248/603601c8Efacc4a04/48d0f8fc910f7660.jpg!q80.dpg',4.70,234,1,1,'11%',189,'active','2025-10-26 17:50:01','2025-10-27 09:39:27'),(123,1,'云南雪莲果','Yacon','低糖水果，清脆爽口，富含膳食纤维，减肥佳品。',6.99,NULL,'斤','500克',88,'https://ts4.tc.mm.bing.net/th/id/OIP-C.S0631c11ANe9KTmaWlXdKQHaFI?rs=1&pid=ImgDetMain&o=7&rm=3',4.60,145,0,0,NULL,112,'active','2025-10-26 17:50:01','2025-10-27 09:38:36'),(124,1,'阳光玫瑰青提','Shine Muscat','网红爆款，玫瑰香味，皮薄无籽，高端葡萄。',42.99,49.99,'斤','500克',48,'https://images.pexels.com/photos/60021/grapes-wine-fruit-vines-60021.jpeg',4.90,423,1,1,'15%',356,'active','2025-10-26 17:50:01','2025-10-27 09:37:24'),(125,1,'日本晴王葡萄','Seio Grape','顶级葡萄，颗粒巨大，香甜多汁，送礼佳品。',88.99,114.11,'盒','500克',22,'https://images.pexels.com/photos/760281/pexels-photo-760281.jpeg',4.90,187,1,1,'40%',145,'active','2025-10-26 17:50:01','2025-10-27 09:37:11'),(126,1,'泰国金枕榴莲肉','Durian Pulp','榴莲果肉，开袋即食，方便快捷，浓郁香甜。',58.99,65.99,'盒','300克',35,'https://images.pexels.com/photos/3910158/pexels-photo-3910158.jpeg',4.80,234,1,1,'12%',198,'active','2025-10-26 17:50:01','2025-10-27 09:36:46'),(127,1,'智利进口蓝莓','Chile Blueberry','颗粒饱满，花青素丰富，保护视力，高端进口。',38.99,49.09,'盒','125克',42,'https://images.pexels.com/photos/1009916/pexels-photo-1009916.jpeg',4.90,198,1,1,'20%',167,'active','2025-10-26 17:50:01','2025-10-27 09:36:15'),(128,1,'墨西哥牛油果','Avocado','营养之王，富含不饱和脂肪酸，沙拉必备。',12.99,14.99,'个','200-250克',78,'https://images.pexels.com/photos/557659/pexels-photo-557659.jpeg',4.80,289,1,1,'15%',234,'active','2025-10-26 17:50:01','2025-10-27 09:35:37'),(153,2,'茄子','Eggplant','紫皮茄子，肉质细嫩，适合红烧、清蒸、炒食。',4.49,NULL,'斤','500克',158,'https://tse2-mm.cn.bing.net/th/id/OIP-C.trx303pSyY0daoo57d0Z4wHaE8?w=280&h=187&c=7&r=0&o=7&pid=1.7&rm=3',4.60,187,0,0,NULL,145,'active','2025-10-26 17:50:01','2025-10-27 09:57:48'),(156,2,'青椒','Green Pepper','翠绿饱满，口感清脆，可生食、炒菜。',4.99,NULL,'斤','500克',175,'https://tse1-mm.cn.bing.net/th/id/OIP-C.OBUqp_uIK4YCvtzzXBlVaQHaE7?w=281&h=187&c=7&r=0&o=7&pid=1.7&rm=3',4.70,198,0,0,NULL,156,'active','2025-10-26 17:50:01','2025-10-27 09:56:58'),(157,2,'西兰花','Broccoli','营养之王，富含维生素，可清炒、白灼、沙拉。',7.99,8.99,'斤','500克',125,'https://tse3-mm.cn.bing.net/th/id/OIP-C.CD7tFLbqezUtiyFX-7swqAHaE7?w=250&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,234,1,1,'13%',189,'active','2025-10-26 17:50:01','2025-10-27 09:56:50'),(158,2,'花菜','Cauliflower','洁白紧实，口感清脆，可清炒、干锅、烧烤。',5.99,NULL,'斤','500克',142,'https://tse2-mm.cn.bing.net/th/id/OIP-C.nH8Guo01DImK-eVEoE_aPAHaE8?w=271&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,187,0,0,NULL,145,'active','2025-10-26 17:50:01','2025-10-27 09:56:38'),(159,2,'四季豆','Green Bean','嫩绿细长，口感脆嫩，可干煸、清炒、凉拌。',6.99,7.99,'斤','500克',138,'https://tse2-mm.cn.bing.net/th/id/OIP-C.NRi9pynTn0aOp6HCbZ84PQHaEJ?w=322&h=181&c=7&r=0&o=7&pid=1.7&rm=3',4.70,178,1,1,'14%',134,'active','2025-10-26 17:50:02','2025-10-27 09:56:25'),(160,2,'荷兰豆','Snow Pea','清脆爽口，营养丰富，可清炒、做沙拉。',8.99,12.12,'斤','500克',115,'https://tse1-mm.cn.bing.net/th/id/OIP-C.LNYvG3qumpArFwGU4H-6tAAAAA?w=277&h=184&c=7&r=0&o=7&pid=1.7&rm=3',4.80,156,1,1,'24%',124,'active','2025-10-26 17:50:02','2025-10-27 09:56:13'),(161,2,'毛豆','Edamame','颗粒饱满，口感绵软，可水煮、清炒、做下酒菜。',7.99,8.99,'斤','500克',125,'https://tse3-mm.cn.bing.net/th/id/OIP-C.pmSAjn3PCTkSBi9ZJlC2vQHaE7?w=259&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,198,0,1,'13%',167,'active','2025-10-26 17:50:02','2025-10-27 09:56:03'),(162,2,'豌豆','Pea','翠绿圆润，清甜可口，可清炒、煲汤、做配菜。',9.99,NULL,'斤','500克',105,'https://tse2-mm.cn.bing.net/th/id/OIP-C.gDkVB3wGpTgVPT7dcbzXjQHaHa?w=189&h=189&c=7&r=0&o=7&pid=1.7&rm=3',4.60,145,0,0,NULL,112,'active','2025-10-26 17:50:02','2025-10-27 09:55:53'),(163,2,'豆芽','Bean Sprout','价格实惠，口感脆嫩，可清炒、凉拌、做汤。',2.99,NULL,'斤','500克',220,'https://tse3-mm.cn.bing.net/th/id/OIP-C.XUqRO13PpGWy0FjDpGciFgHaE8?w=256&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.50,234,0,0,NULL,198,'active','2025-10-26 17:50:02','2025-10-27 09:55:42'),(173,3,'芒果汁','Mango Juice','海南金煌芒果榨汁，果香浓郁，口感醇厚。',13.99,15.99,'瓶','500ml',92,'https://tse1-mm.cn.bing.net/th/id/OIP-C.iRVIS_wDwFsarjn7oakwpgHaE8?w=265&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,212,1,1,'14%',167,'active','2025-10-26 17:50:02','2025-10-27 11:41:39'),(175,3,'芹菜汁','Celery Juice','新鲜芹菜榨汁，清热解毒，降压降脂。',9.99,NULL,'瓶','500ml',98,'https://tse4-mm.cn.bing.net/th/id/OIP-C.J9rg0rgB_ugeMYVYr-kbXwHaEJ?w=307&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.50,112,0,0,NULL,76,'active','2025-10-26 17:50:02','2025-10-27 11:41:24'),(176,3,'黄瓜汁','Cucumber Juice','清新黄瓜榨汁，补水美容，清凉解渴。',8.99,9.99,'瓶','500ml',115,'https://tse4-mm.cn.bing.net/th/id/OIP-C.T-zmb-b9jo-u5pCeB_ngDAAAAA?w=269&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.60,134,0,1,'11%',98,'active','2025-10-26 17:50:02','2025-10-27 11:41:11'),(177,3,'西红柿汁','Tomato Juice Fresh','新鲜西红柿榨汁，富含番茄红素，美容养颜。',10.99,NULL,'瓶','500ml',108,'https://tse3-mm.cn.bing.net/th/id/OIP-C.NwfkwqAHMe9ovJV7nDEIcQHaJ-?w=132&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,156,1,0,NULL,124,'active','2025-10-26 17:50:02','2025-10-27 11:41:00'),(178,3,'甜菜根汁','Beetroot Juice','紫红甜菜根榨汁，富含铁元素，补血养颜。',12.99,14.99,'瓶','500ml',85,'https://tse1-mm.cn.bing.net/th/id/OIP-C.08F2ChWdTOw3y-72EK2cSAHaE7?w=274&h=182&c=7&r=0&o=7&pid=1.7&rm=3',4.60,98,0,1,'15%',67,'active','2025-10-26 17:50:02','2025-10-27 11:40:46'),(179,3,'综合果蔬汁','Mixed Juice','多种水果蔬菜混合榨汁，营养均衡，口感丰富。',14.99,19.53,'瓶','500ml',95,'https://tse2-mm.cn.bing.net/th/id/OIP-C.eZDkxD2oEkjekTupOQmvwAHaEl?w=302&h=187&c=7&r=0&o=7&pid=1.7&rm=3',4.80,198,1,1,'12%',156,'active','2025-10-26 17:50:02','2025-10-27 11:40:31'),(180,3,'苹果胡萝卜汁','Apple Carrot','苹果与胡萝卜完美搭配，香甜营养，护眼养颜。',11.99,13.99,'瓶','500ml',102,'https://tse1-mm.cn.bing.net/th/id/OIP-C.CObJJWtWQ3cJioPX68RhyQHaE7?w=291&h=194&c=7&r=0&o=7&pid=1.7&rm=3',4.70,167,1,1,'17%',134,'active','2025-10-26 17:50:02','2025-10-27 11:39:42'),(181,3,'橙子菠萝汁','Orange Pineapple','清爽果香，酸甜适中，富含维生素C。',13.99,19.44,'瓶','500ml',88,'https://tse4-mm.cn.bing.net/th/id/OIP-C.RAXSEUyfcSwEK3dHENA89wHaG6?w=209&h=195&c=7&r=0&o=7&pid=1.7&rm=3',4.80,189,0,1,'33%',145,'active','2025-10-26 17:50:02','2025-10-27 11:39:32'),(183,3,'葡萄汁','Grape Juice','新鲜葡萄榨汁，香甜醇厚，富含抗氧化物质。',12.99,15.98,'瓶','500ml',108,'https://tse3-mm.cn.bing.net/th/id/OIP-C.0V9wkG1Y88B77c2WRrh3agHaC9?w=331&h=140&c=7&r=0&o=7&pid=1.7&rm=3',4.80,187,1,1,'29%',156,'active','2025-10-26 17:50:02','2025-10-27 11:39:18'),(198,4,'有机西兰花','Organic Broccoli','营养之王，有机种植，富含维生素和矿物质。',12.99,14.99,'斤','500克',88,'https://tse2-mm.cn.bing.net/th/id/OIP-C.uqRySiVHiaeQn-FRKox5FQHaE7?w=291&h=193&c=7&r=0&o=7&pid=1.7&rm=3',4.80,234,1,1,'15%',189,'active','2025-10-26 17:50:02','2025-10-27 12:03:54'),(199,4,'有机菠菜','Organic Spinach','有机种植菠菜，叶片翠绿，富含铁元素。',8.99,NULL,'斤','500克',105,'https://tse4-mm.cn.bing.net/th/id/OIP-C.z5YSeyIF9f3niXBhXi5-tgHaE8?w=255&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,178,0,0,NULL,134,'active','2025-10-26 17:50:02','2025-10-27 12:03:39'),(200,4,'有机小白菜','Organic Baby Bok','有机栽培小白菜，口感鲜嫩，易煮熟透。',6.99,7.99,'斤','500克',125,'https://img.alicdn.com/bao/uploaded/i1/2996396049/O1CN01ns3khn1uYUc7xkOhQ_!!2996396049.jpg',4.60,156,0,1,'14%',112,'active','2025-10-26 17:50:02','2025-10-27 12:03:25'),(201,4,'有机芹菜','Organic Celery','有机种植芹菜，清香爽脆，富含膳食纤维。',7.99,NULL,'斤','500克',95,'https://tse2-mm.cn.bing.net/th/id/OIP-C.hTTzcGnhaQK6j126cI-FwgHaFS?w=235&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.70,145,1,0,NULL,98,'active','2025-10-26 17:50:02','2025-10-27 12:02:36'),(202,4,'有机韭菜','Organic Chives','有机栽培韭菜，韭香浓郁，营养丰富。',9.99,10.99,'斤','500克',82,'https://tse2-mm.cn.bing.net/th/id/OIP-C.e_vwQvW6mwzeeN8HbFMwxAHaFj?w=241&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.60,134,0,1,'10%',87,'active','2025-10-26 17:50:02','2025-10-27 12:02:07'),(203,4,'有机茼蒿','Organic Garland','有机种植茼蒿，清香独特，火锅配菜佳品。',8.99,NULL,'斤','500克',78,'https://tse2-mm.cn.bing.net/th/id/OIP-C.oJ2Z6UJIYI_jd4pUOUBKiwHaE7?w=272&h=181&c=7&r=0&o=7&pid=1.7&rm=3',4.70,123,1,0,NULL,89,'active','2025-10-26 17:50:02','2025-10-27 12:01:57'),(204,4,'有机苹果','Organic Apple','有机种植苹果，香脆甜美，无农药残留。',15.99,17.99,'斤','500克',92,'https://tse4-mm.cn.bing.net/th/id/OIP-C.EmRSl71Zc0TfOwWmB_cHRQHaE8?w=291&h=194&c=7&r=0&o=7&pid=1.7&rm=3',4.80,234,1,1,'13%',189,'active','2025-10-26 17:50:02','2025-10-27 12:01:46'),(205,4,'有机香蕉','Organic Banana','有机栽培香蕉，香甜软糯，富含钾元素。',12.99,NULL,'斤','500克',105,'https://tse3-mm.cn.bing.net/th/id/OIP-C.df569sdHiyTmVOsEED0nZQHaE7?w=290&h=194&c=7&r=0&o=7&pid=1.7&rm=3',4.70,198,0,0,NULL,156,'active','2025-10-26 17:50:02','2025-10-27 12:01:34'),(206,4,'有机橙子','Organic Orange','有机种植橙子，汁多味甜，富含维生素C。',13.99,15.99,'斤','500克',88,'https://tse1-mm.cn.bing.net/th/id/OIP-C.VxCarO001wEAREZCC0QZAQHaLH?w=119&h=180&c=7&r=0&o=7&pid=1.7&rm=3',4.80,212,1,1,'14%',167,'active','2025-10-26 17:50:02','2025-10-27 12:00:38'),(207,4,'有机草莓','Organic Strawberry','有机栽培草莓，颗粒饱满，香甜多汁。',32.99,37.12,'斤','500克',42,'https://tse2-mm.cn.bing.net/th/id/OIP-C.Qk3XWb409HgdtY2UGCiRPgHaE7?w=290&h=192&c=7&r=0&o=7&pid=1.7&rm=3',4.90,289,1,1,'28%',234,'active','2025-10-26 17:50:02','2025-10-27 11:58:49'),(208,4,'有机蓝莓','Organic Blueberry','有机种植蓝莓，富含花青素，保护视力。',45.99,49.99,'盒','125克',38,'https://tse1-mm.cn.bing.net/th/id/OIP-C.tRNgHUdU2_cX-UIYRj9muwHaE7?w=285&h=189&c=7&r=0&o=7&pid=1.7&rm=3',4.90,198,1,1,'9%',167,'active','2025-10-26 17:50:02','2025-10-27 11:58:10');
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recharge_amounts`
--

DROP TABLE IF EXISTS `recharge_amounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recharge_amounts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `amount` decimal(10,2) NOT NULL COMMENT '充值金额',
  `bonus_amount` decimal(10,2) DEFAULT '0.00' COMMENT '赠送金额',
  `is_active` tinyint(1) DEFAULT '1' COMMENT '是否启用',
  `sort_order` int DEFAULT '0' COMMENT '排序',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_amount` (`amount`)
) ENGINE=InnoDB AUTO_INCREMENT=37 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='充值金额配置表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recharge_amounts`
--

LOCK TABLES `recharge_amounts` WRITE;
/*!40000 ALTER TABLE `recharge_amounts` DISABLE KEYS */;
INSERT INTO `recharge_amounts` VALUES (1,100.00,0.00,1,1,'2025-10-20 14:26:10','2025-10-20 14:26:10'),(2,300.00,30.00,1,2,'2025-10-20 14:26:10','2025-10-20 14:26:10'),(3,500.00,80.00,1,3,'2025-10-20 14:26:10','2025-10-20 14:26:10'),(4,1000.00,200.00,1,4,'2025-10-20 14:26:10','2025-10-20 14:26:10'),(5,2000.00,500.00,1,5,'2025-10-20 14:26:10','2025-10-20 14:26:10'),(6,5000.00,1500.00,1,6,'2025-10-20 14:26:10','2025-10-20 14:26:10');
/*!40000 ALTER TABLE `recharge_amounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recharge_records`
--

DROP TABLE IF EXISTS `recharge_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recharge_records` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `amount` decimal(10,2) NOT NULL COMMENT '充值金额',
  `bonus_amount` decimal(10,2) DEFAULT '0.00' COMMENT '赠送金额',
  `total_amount` decimal(10,2) NOT NULL COMMENT '实际到账金额',
  `payment_method` varchar(20) NOT NULL COMMENT '支付方式: alipay, wechat, bank',
  `payment_status` enum('pending','success','failed','cancelled') DEFAULT 'pending' COMMENT '支付状态',
  `transaction_id` varchar(100) DEFAULT NULL COMMENT '第三方交易ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_payment_status` (`payment_status`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `recharge_records_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='充值记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recharge_records`
--

LOCK TABLES `recharge_records` WRITE;
/*!40000 ALTER TABLE `recharge_records` DISABLE KEYS */;
INSERT INTO `recharge_records` VALUES (1,6,100.00,0.00,100.00,'wechat','success','TXN_1760971836703_e4lur72b1','2025-10-05 09:15:20','2025-10-05 09:15:25'),(2,6,100.00,0.00,100.00,'alipay','success','TXN_1760971940484_6epmf6pcj','2025-10-08 14:32:10','2025-10-08 14:32:15'),(3,6,300.00,30.00,330.00,'wechat','success','TXN_1760971962452_pttsk9r0e','2025-10-12 16:45:33','2025-10-12 16:45:38'),(4,6,5000.00,1500.00,6500.00,'bank','success','TXN_1760972026421_o3vb19b4u','2025-10-15 10:20:15','2025-10-15 10:20:20'),(5,6,5000.00,1500.00,6500.00,'alipay','success','TXN_1760972381006_gr3c2e37a','2025-10-18 13:55:40','2025-10-18 13:55:45'),(6,6,100.00,0.00,100.00,'wechat','success','TXN_1760976727843_t4ayf14hr','2025-10-19 11:28:15','2025-10-19 11:28:20'),(7,6,100.00,0.00,100.00,'alipay','success','TXN_1760978001916_ho176q3kl','2025-10-20 16:33:21','2025-10-20 16:33:22'),(8,6,100.00,0.00,100.00,'wechat','success','TXN_1760978109595_hxwtopgqj','2025-10-20 20:18:45','2025-10-20 20:18:50'),(9,6,100.00,0.00,100.00,'bank','success','TXN_1761007193539_375z6o9nw','2025-10-21 00:39:54','2025-10-21 00:39:54'),(10,6,300.00,30.00,330.00,'alipay','success','TXN_1761041147031_2feklcxgp','2025-10-21 10:05:49','2025-10-21 10:05:49'),(11,6,5000.00,1500.00,6500.00,'alipay','success','TXN_1761043578202_wrqq9c0yc','2025-10-21 10:46:20','2025-10-21 10:46:21');
/*!40000 ALTER TABLE `recharge_records` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER `tr_recharge_success` AFTER UPDATE ON `recharge_records` FOR EACH ROW BEGIN
    IF NEW.payment_status = 'success' AND OLD.payment_status != 'success' THEN
        -- 更新用户余额
        UPDATE users 
        SET balance = balance + NEW.total_amount,
            total_recharge = total_recharge + NEW.amount
        WHERE id = NEW.user_id;
        
        -- 记录余额变动
        INSERT INTO balance_transactions (
            user_id, transaction_type, amount, 
            balance_before, balance_after, 
            related_id, description
        ) VALUES (
            NEW.user_id, 'recharge', NEW.total_amount,
            (SELECT balance - NEW.total_amount FROM users WHERE id = NEW.user_id),
            (SELECT balance FROM users WHERE id = NEW.user_id),
            NEW.id, CONCAT('充值到账 ¥', NEW.total_amount)
        );
        
        -- 简化版会员等级更新：充值后自动升级
        UPDATE users 
        SET membership_level = CASE 
            WHEN total_recharge >= 5000 THEN '钻石会员'
            WHEN total_recharge >= 2000 THEN '黄金会员'
            WHEN total_recharge >= 500 THEN '白银会员'
            ELSE '普通会员'
        END
        WHERE id = NEW.user_id;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `review_likes`
--

DROP TABLE IF EXISTS `review_likes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `review_likes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `review_id` int NOT NULL COMMENT '评价ID',
  `user_id` int NOT NULL COMMENT '用户ID',
  `type` tinyint NOT NULL COMMENT '类型：1=点赞，-1=踩',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_review` (`review_id`,`user_id`),
  KEY `idx_review_id` (`review_id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='评价点赞记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `review_likes`
--

LOCK TABLES `review_likes` WRITE;
/*!40000 ALTER TABLE `review_likes` DISABLE KEYS */;
INSERT INTO `review_likes` VALUES (8,8,6,1,'2025-10-20 13:37:56'),(10,7,6,1,'2025-10-20 13:44:39'),(12,1,6,1,'2025-10-20 13:45:42'),(13,3,6,1,'2025-10-20 13:45:48'),(16,2,6,-1,'2025-10-20 13:47:06'),(18,6,6,-1,'2025-10-21 04:52:08'),(21,11,6,1,'2025-10-21 06:59:10'),(23,15,6,1,'2025-10-25 06:26:10'),(24,14,6,1,'2025-10-25 06:26:12'),(25,13,6,1,'2025-10-25 06:26:14');
/*!40000 ALTER TABLE `review_likes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reviews`
--

DROP TABLE IF EXISTS `reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reviews` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL COMMENT '用户ID',
  `product_id` int NOT NULL COMMENT '商品ID',
  `order_id` int DEFAULT NULL COMMENT '订单ID',
  `rating` int NOT NULL COMMENT '评分（1-5星）',
  `comment` text COMMENT '评价内容',
  `images` text COMMENT '评价图片（JSON数组）',
  `likes` int NOT NULL DEFAULT '0' COMMENT '点赞数',
  `dislikes` int NOT NULL DEFAULT '0' COMMENT '踩数',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '评价时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `order_id` (`order_id`),
  KEY `idx_product` (`product_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_created` (`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reviews`
--

LOCK TABLES `reviews` WRITE;
/*!40000 ALTER TABLE `reviews` DISABLE KEYS */;
INSERT INTO `reviews` VALUES (1,4,1,NULL,5,'苹果非常脆甜，非常适合零食！肯定会再次购买。',NULL,3,0,'2025-10-17 13:21:27','2025-10-24 00:14:41'),(2,1,1,NULL,5,'质量很好，个头大，很新鲜！',NULL,5,1,'2025-10-17 13:21:27','2025-10-24 00:14:41'),(3,2,2,NULL,4,'香蕉很甜，成熟度刚好，家人都很喜欢。',NULL,4,0,'2025-10-17 13:21:27','2025-10-24 00:14:41'),(4,3,16,NULL,5,'有机菠菜很新鲜，叶子翠绿，做菜很好吃。',NULL,1,0,'2025-10-17 13:21:27','2025-10-24 00:14:41'),(5,1,3,NULL,5,'红富士苹果口感非常好，又脆又甜，值得购买！',NULL,14,0,'2025-10-17 13:21:27','2025-10-24 00:14:41'),(6,2,5,NULL,5,'车厘子超级新鲜，个头大，很甜，就是有点贵。',NULL,12,1,'2025-10-17 13:21:27','2025-10-24 00:14:41'),(7,6,5,NULL,5,NULL,'[]',6,0,'2025-10-19 13:40:44','2025-10-24 00:14:41'),(8,6,3,NULL,5,'123','[]',1,0,'2025-10-19 13:44:48','2025-10-24 00:14:41'),(9,6,3,69,5,'很好吃 很大的大苹果','[]',0,0,'2025-10-21 12:40:25','2025-10-24 00:14:41'),(10,6,12,64,5,'好吃的中国台湾凤梨','[]',0,0,'2025-10-21 13:06:03','2025-10-24 00:14:41'),(11,6,7,95,5,'good','[]',1,0,'2025-10-21 13:37:26','2025-10-24 00:14:41'),(12,6,3,66,5,'吃腻了','[]',0,0,'2025-10-21 13:39:02','2025-10-24 00:14:41'),(13,6,5,106,5,'henhaochi de chelizi','[]',1,0,'2025-10-21 17:21:02','2025-10-25 14:26:14'),(14,6,12,107,5,'疯了','[]',1,0,'2025-10-21 18:06:23','2025-10-25 14:26:12'),(15,6,3,112,5,'11','[]',1,0,'2025-10-23 19:48:13','2025-10-25 14:26:10');
/*!40000 ALTER TABLE `reviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL COMMENT '用户名',
  `nickname` varchar(50) DEFAULT NULL COMMENT '用户昵称',
  `password` varchar(255) NOT NULL COMMENT '密码（加密）',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `email` varchar(100) DEFAULT NULL COMMENT '用户邮箱',
  `role` varchar(20) DEFAULT 'user' COMMENT '用户角色：user-普通用户，admin-管理员',
  `status` varchar(20) DEFAULT 'active' COMMENT '用户状态：active-正常，inactive-禁用',
  `avatar` text COMMENT '用户头像（base64 或 URL）',
  `member_since` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `balance` decimal(10,2) DEFAULT '0.00' COMMENT '用户余额',
  `membership_level` varchar(20) DEFAULT '普通会员' COMMENT '会员等级',
  `total_recharge` decimal(10,2) DEFAULT '0.00' COMMENT '累计充值金额',
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `phone` (`phone`),
  KEY `idx_username` (`username`),
  KEY `idx_phone` (`phone`),
  KEY `idx_users_balance` (`balance`),
  KEY `idx_users_membership_level` (`membership_level`),
  KEY `idx_role` (`role`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'张三','','$2a$10$N9qo8uLOickgx2ZMRZoMye1Qx7I3LdSKOJakz7/6wQY1Qb6/C8S7i','13800138001','','admin','active','https://robohash.org/zhangsan?size=200x200','2025-10-17 13:21:27','2025-10-17 13:21:27','2025-10-26 19:44:25',0.00,'普通会员',0.00),(2,'李四',NULL,'$2a$10$N9qo8uLOickgx2ZMRZoMye1Qx7I3LdSKOJakz7/6wQY1Qb6/C8S7i','13800138002',NULL,'user','active','https://robohash.org/lisi?size=200x200','2025-10-17 13:21:27','2025-10-17 13:21:27','2025-10-23 23:33:57',0.00,'普通会员',0.00),(3,'王五',NULL,'$2a$10$N9qo8uLOickgx2ZMRZoMye1Qx7I3LdSKOJakz7/6wQY1Qb6/C8S7i','13800138003',NULL,'user','active','https://robohash.org/wangwu?size=200x200','2025-10-17 13:21:27','2025-10-17 13:21:27','2025-10-17 13:39:33',0.00,'普通会员',0.00),(4,'索菲亚·卡特',NULL,'$2a$10$N9qo8uLOickgx2ZMRZoMye1Qx7I3LdSKOJakz7/6wQY1Qb6/C8S7i','13800138004',NULL,'user','active','https://robohash.org/sophia?size=200x200&set=set4','2025-10-17 13:21:27','2025-10-17 13:21:27','2025-10-17 13:39:33',0.00,'普通会员',0.00),(6,'123456',NULL,'$2a$10$NL.mOHa5YEC6FWiUrRPn5ut87D..Sq0S2e6o/31qMNB91r29Ymo4a','13132999841',NULL,'admin','active','data:image/jpeg;base64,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','2025-10-17 14:14:36','2025-10-17 14:14:36','2025-10-24 00:09:57',11.00,'钻石会员',16200.00),(11,'1234567',NULL,'$2a$10$UqDk7oUgGK9GQX2cNIFi9.evT1u.bKYDzRXzhaL.yuXUmEg.AAZDW','13132999800',NULL,'user','active',NULL,'2025-10-26 19:58:48','2025-10-26 19:58:48','2025-10-26 19:58:48',0.00,'普通会员',0.00);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `v_products_with_category`
--

DROP TABLE IF EXISTS `v_products_with_category`;
/*!50001 DROP VIEW IF EXISTS `v_products_with_category`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_products_with_category` AS SELECT 
 1 AS `id`,
 1 AS `category_id`,
 1 AS `name`,
 1 AS `name_en`,
 1 AS `description`,
 1 AS `price`,
 1 AS `original_price`,
 1 AS `unit`,
 1 AS `weight`,
 1 AS `stock`,
 1 AS `image_url`,
 1 AS `rating`,
 1 AS `review_count`,
 1 AS `is_new`,
 1 AS `is_discount`,
 1 AS `discount_rate`,
 1 AS `sales_count`,
 1 AS `created_at`,
 1 AS `updated_at`,
 1 AS `category_name`,
 1 AS `category_name_en`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_user_balance_info`
--

DROP TABLE IF EXISTS `v_user_balance_info`;
/*!50001 DROP VIEW IF EXISTS `v_user_balance_info`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_user_balance_info` AS SELECT 
 1 AS `id`,
 1 AS `username`,
 1 AS `balance`,
 1 AS `membership_level`,
 1 AS `total_recharge`,
 1 AS `discount_rate`,
 1 AS `benefits`,
 1 AS `total_recharge_amount`,
 1 AS `total_consumed_amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_user_order_stats`
--

DROP TABLE IF EXISTS `v_user_order_stats`;
/*!50001 DROP VIEW IF EXISTS `v_user_order_stats`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_user_order_stats` AS SELECT 
 1 AS `user_id`,
 1 AS `username`,
 1 AS `total_orders`,
 1 AS `total_spent`,
 1 AS `pending_orders`,
 1 AS `completed_orders`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `verification_codes`
--

DROP TABLE IF EXISTS `verification_codes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `verification_codes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `phone` varchar(20) NOT NULL COMMENT '手机号',
  `code` varchar(10) NOT NULL COMMENT '验证码',
  `type` enum('register','login','reset_password') DEFAULT 'register' COMMENT '验证码类型',
  `is_used` tinyint(1) DEFAULT '0' COMMENT '是否已使用',
  `expired_at` datetime NOT NULL COMMENT '过期时间',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_phone` (`phone`),
  KEY `idx_code` (`code`),
  KEY `idx_expired` (`expired_at`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='验证码表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `verification_codes`
--

LOCK TABLES `verification_codes` WRITE;
/*!40000 ALTER TABLE `verification_codes` DISABLE KEYS */;
INSERT INTO `verification_codes` VALUES (1,'025 1296 1525','513831','register',0,'2025-10-18 13:34:28','2025-10-18 21:29:28');
/*!40000 ALTER TABLE `verification_codes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'fresh_harvest'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_process_balance_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `sp_process_balance_payment`(IN `p_user_id` INT, IN `p_amount` DECIMAL(10,2), IN `p_order_id` INT, IN `p_description` VARCHAR(255))
BEGIN
    DECLARE v_current_balance DECIMAL(10,2);
    DECLARE v_new_balance DECIMAL(10,2);
    
    -- 获取当前余额
    SELECT COALESCE(balance, 0) INTO v_current_balance FROM users WHERE id = p_user_id;
    
    -- 检查余额是否足够
    IF v_current_balance < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '余额不足';
    END IF;
    
    -- 计算新余额
    SET v_new_balance = v_current_balance - p_amount;
    
    -- 更新用户余额
    UPDATE users SET balance = v_new_balance WHERE id = p_user_id;
    
    -- 记录余额变动
    INSERT INTO balance_transactions (
        user_id, transaction_type, amount, 
        balance_before, balance_after, 
        related_id, description
    ) VALUES (
        p_user_id, 'purchase', -p_amount,
        v_current_balance, v_new_balance,
        p_order_id, p_description
    );
    
    -- 返回支付结果
    SELECT 
        'success' as status,
        v_current_balance as balance_before,
        v_new_balance as balance_after,
        p_amount as paid_amount;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_process_recharge` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `sp_process_recharge`(IN `p_user_id` INT, IN `p_amount` DECIMAL(10,2), IN `p_payment_method` VARCHAR(20), IN `p_transaction_id` VARCHAR(100))
BEGIN
    DECLARE v_bonus_amount DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_total_amount DECIMAL(10,2);
    DECLARE v_recharge_id INT;
    
    -- 计算赠送金额
    SELECT bonus_amount INTO v_bonus_amount
    FROM recharge_amounts 
    WHERE amount = p_amount AND is_active = TRUE;
    
    SET v_total_amount = p_amount + IFNULL(v_bonus_amount, 0.00);
    
    -- 插入充值记录
    INSERT INTO recharge_records (
        user_id, amount, bonus_amount, total_amount, 
        payment_method, transaction_id, payment_status
    ) VALUES (
        p_user_id, p_amount, v_bonus_amount, v_total_amount,
        p_payment_method, p_transaction_id, 'success'
    );
    
    SET v_recharge_id = LAST_INSERT_ID();
    
    -- 返回充值信息
    SELECT 
        v_recharge_id as recharge_id,
        p_amount as recharge_amount,
        v_bonus_amount as bonus_amount,
        v_total_amount as total_amount,
        'success' as status;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `v_products_with_category`
--

/*!50001 DROP VIEW IF EXISTS `v_products_with_category`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `v_products_with_category` AS select `p`.`id` AS `id`,`p`.`category_id` AS `category_id`,`p`.`name` AS `name`,`p`.`name_en` AS `name_en`,`p`.`description` AS `description`,`p`.`price` AS `price`,`p`.`original_price` AS `original_price`,`p`.`unit` AS `unit`,`p`.`weight` AS `weight`,`p`.`stock` AS `stock`,`p`.`image_url` AS `image_url`,`p`.`rating` AS `rating`,`p`.`review_count` AS `review_count`,`p`.`is_new` AS `is_new`,`p`.`is_discount` AS `is_discount`,`p`.`discount_rate` AS `discount_rate`,`p`.`sales_count` AS `sales_count`,`p`.`created_at` AS `created_at`,`p`.`updated_at` AS `updated_at`,`c`.`name` AS `category_name`,`c`.`name_en` AS `category_name_en` from (`products` `p` left join `categories` `c` on((`p`.`category_id` = `c`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_user_balance_info`
--

/*!50001 DROP VIEW IF EXISTS `v_user_balance_info`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `v_user_balance_info` AS select `u`.`id` AS `id`,`u`.`username` AS `username`,coalesce(`u`.`balance`,0) AS `balance`,coalesce(`u`.`membership_level`,'普通会员') AS `membership_level`,coalesce(`u`.`total_recharge`,0) AS `total_recharge`,coalesce(`ml`.`discount_rate`,1.00) AS `discount_rate`,coalesce(`ml`.`benefits`,'基础购物体验') AS `benefits`,coalesce(sum((case when (`bt`.`transaction_type` = 'recharge') then `bt`.`amount` else 0 end)),0) AS `total_recharge_amount`,coalesce(sum((case when (`bt`.`transaction_type` = 'purchase') then abs(`bt`.`amount`) else 0 end)),0) AS `total_consumed_amount` from ((`users` `u` left join `membership_levels` `ml` on((`u`.`membership_level` = `ml`.`level_name`))) left join `balance_transactions` `bt` on((`u`.`id` = `bt`.`user_id`))) group by `u`.`id`,`u`.`username`,`u`.`balance`,`u`.`membership_level`,`u`.`total_recharge`,`ml`.`discount_rate`,`ml`.`benefits` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_user_order_stats`
--

/*!50001 DROP VIEW IF EXISTS `v_user_order_stats`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `v_user_order_stats` AS select `u`.`id` AS `user_id`,`u`.`username` AS `username`,count(distinct `o`.`id`) AS `total_orders`,coalesce(sum(`o`.`total_amount`),0) AS `total_spent`,sum((case when (`o`.`status` = 'pending') then 1 else 0 end)) AS `pending_orders`,sum((case when (`o`.`status` = 'delivered') then 1 else 0 end)) AS `completed_orders` from (`users` `u` left join `orders` `o` on((`u`.`id` = `o`.`user_id`))) group by `u`.`id`,`u`.`username` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-10-30 18:10:00
