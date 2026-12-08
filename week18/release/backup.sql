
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
DROP TABLE IF EXISTS `clinic_appointments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinic_appointments` (
  `appointment_id` bigint NOT NULL AUTO_INCREMENT,
  `appointment_date` date NOT NULL,
  `reason_for_visit` varchar(255) DEFAULT NULL,
  `pet_id` bigint NOT NULL,
  `vet_id` bigint NOT NULL,
  PRIMARY KEY (`appointment_id`),
  KEY `FKgsvem1q6yjbr5bita3o6lu5x0` (`pet_id`),
  KEY `FK3lx5xnndip65gt6w58ww9hj42` (`vet_id`),
  CONSTRAINT `FK3lx5xnndip65gt6w58ww9hj42` FOREIGN KEY (`vet_id`) REFERENCES `clinic_veterinarians` (`vet_id`),
  CONSTRAINT `FKgsvem1q6yjbr5bita3o6lu5x0` FOREIGN KEY (`pet_id`) REFERENCES `clinic_pets` (`pet_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `clinic_appointments` WRITE;
/*!40000 ALTER TABLE `clinic_appointments` DISABLE KEYS */;
INSERT INTO `clinic_appointments` VALUES (1,'2026-12-08','Annual checkup',1,1),(2,'2026-12-22','Release rehearsal checkup',1,1);
/*!40000 ALTER TABLE `clinic_appointments` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `clinic_owners`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinic_owners` (
  `owner_id` bigint NOT NULL AUTO_INCREMENT,
  `first_name` varchar(255) NOT NULL,
  `last_name` varchar(255) NOT NULL,
  `phone_number` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`owner_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `clinic_owners` WRITE;
/*!40000 ALTER TABLE `clinic_owners` DISABLE KEYS */;
INSERT INTO `clinic_owners` VALUES (1,'Alex','Santos','09123456789');
/*!40000 ALTER TABLE `clinic_owners` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `clinic_pets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinic_pets` (
  `pet_id` bigint NOT NULL AUTO_INCREMENT,
  `age` int DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `species` varchar(255) DEFAULT NULL,
  `owner_id` bigint NOT NULL,
  PRIMARY KEY (`pet_id`),
  KEY `FKgpniygtmg4v9e70xejag65sqm` (`owner_id`),
  CONSTRAINT `FKgpniygtmg4v9e70xejag65sqm` FOREIGN KEY (`owner_id`) REFERENCES `clinic_owners` (`owner_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `clinic_pets` WRITE;
/*!40000 ALTER TABLE `clinic_pets` DISABLE KEYS */;
INSERT INTO `clinic_pets` VALUES (1,3,'Mochi','Dog',1),(3,2,'Week15TempPet','Cat',1);
/*!40000 ALTER TABLE `clinic_pets` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `clinic_vaccination_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinic_vaccination_records` (
  `vaccination_date` date NOT NULL,
  `vaccine_name` varchar(255) NOT NULL,
  `pet_id` bigint NOT NULL,
  PRIMARY KEY (`pet_id`,`vaccination_date`,`vaccine_name`),
  CONSTRAINT `FKke4qb6mmse6ywjsx0rkg1gyfy` FOREIGN KEY (`pet_id`) REFERENCES `clinic_pets` (`pet_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `clinic_vaccination_records` WRITE;
/*!40000 ALTER TABLE `clinic_vaccination_records` DISABLE KEYS */;
INSERT INTO `clinic_vaccination_records` VALUES ('2026-12-08','Rabies',1);
/*!40000 ALTER TABLE `clinic_vaccination_records` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `clinic_veterinarians`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinic_veterinarians` (
  `vet_id` bigint NOT NULL AUTO_INCREMENT,
  `appointment_count` int NOT NULL,
  `first_name` varchar(255) NOT NULL,
  `last_name` varchar(255) NOT NULL,
  `specialization` varchar(255) DEFAULT NULL,
  `version` bigint NOT NULL,
  PRIMARY KEY (`vet_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `clinic_veterinarians` WRITE;
/*!40000 ALTER TABLE `clinic_veterinarians` DISABLE KEYS */;
INSERT INTO `clinic_veterinarians` VALUES (1,1,'Jamie','Reyes','General Practice',1);
/*!40000 ALTER TABLE `clinic_veterinarians` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `pet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pet` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `breed` varchar(255) DEFAULT NULL,
  `microchip_number` varchar(255) NOT NULL,
  `name` varchar(100) NOT NULL,
  `species` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKk92of6wx70ej50626uc0vvdm7` (`microchip_number`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `pet` WRITE;
/*!40000 ALTER TABLE `pet` DISABLE KEYS */;
INSERT INTO `pet` VALUES (1,'Golden Retriever','CHIP001','Buddy','Dog'),(2,'Persian','CHIP002','Mochi','Cat'),(3,'Labrador','CHIP003','Max','Dog');
/*!40000 ALTER TABLE `pet` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `student_course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_course` (
  `student_id` bigint NOT NULL,
  `course_id` bigint NOT NULL,
  PRIMARY KEY (`student_id`,`course_id`),
  KEY `FKb3k7db3wmyirru0k300fx0dwl` (`course_id`),
  CONSTRAINT `FK4h8rvpxlqn3pjg3g3bll6pjem` FOREIGN KEY (`student_id`) REFERENCES `week9_students` (`id`),
  CONSTRAINT `FKb3k7db3wmyirru0k300fx0dwl` FOREIGN KEY (`course_id`) REFERENCES `week9_courses` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `student_course` WRITE;
/*!40000 ALTER TABLE `student_course` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_course` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `week9_courses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `week9_courses` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `course_code` varchar(255) NOT NULL,
  `title` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK6n0x8chme6iblgb6b1krlw0af` (`course_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `week9_courses` WRITE;
/*!40000 ALTER TABLE `week9_courses` DISABLE KEYS */;
/*!40000 ALTER TABLE `week9_courses` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `week9_departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `week9_departments` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKl7m8nc9gf30hhd4auhqbv0ay6` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `week9_departments` WRITE;
/*!40000 ALTER TABLE `week9_departments` DISABLE KEYS */;
INSERT INTO `week9_departments` VALUES (1,'Information Technology');
/*!40000 ALTER TABLE `week9_departments` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `week9_employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `week9_employees` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `department_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKi3dojwlf52toa45gcrtoag372` (`department_id`),
  CONSTRAINT `FKi3dojwlf52toa45gcrtoag372` FOREIGN KEY (`department_id`) REFERENCES `week9_departments` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `week9_employees` WRITE;
/*!40000 ALTER TABLE `week9_employees` DISABLE KEYS */;
INSERT INTO `week9_employees` VALUES (1,'Taylor Morgan',1),(2,'Jordan Lee',1);
/*!40000 ALTER TABLE `week9_employees` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `week9_enrollments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `week9_enrollments` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `enrollment_date` date NOT NULL,
  `grade` varchar(255) DEFAULT NULL,
  `course_id` bigint NOT NULL,
  `student_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_week9_student_course` (`student_id`,`course_id`),
  KEY `FKrs3t9su2gi5hg14y3dlrgd6ra` (`course_id`),
  CONSTRAINT `FK82s88opfc5kk5oj5upvbynqs2` FOREIGN KEY (`student_id`) REFERENCES `week9_students` (`id`),
  CONSTRAINT `FKrs3t9su2gi5hg14y3dlrgd6ra` FOREIGN KEY (`course_id`) REFERENCES `week9_courses` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `week9_enrollments` WRITE;
/*!40000 ALTER TABLE `week9_enrollments` DISABLE KEYS */;
/*!40000 ALTER TABLE `week9_enrollments` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `week9_students`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `week9_students` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `student_number` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK5ujkqwmmnrxqa89rkxv9qkxhb` (`student_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `week9_students` WRITE;
/*!40000 ALTER TABLE `week9_students` DISABLE KEYS */;
/*!40000 ALTER TABLE `week9_students` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `week9_user_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `week9_user_profiles` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `bio` varchar(255) DEFAULT NULL,
  `full_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `week9_user_profiles` WRITE;
/*!40000 ALTER TABLE `week9_user_profiles` DISABLE KEYS */;
/*!40000 ALTER TABLE `week9_user_profiles` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `week9_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `week9_users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(255) NOT NULL,
  `profile_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK7evvtuuqmuy282by50t5fju5b` (`profile_id`),
  CONSTRAINT `FKm04mq4035q9cqmi7ntsqxp55w` FOREIGN KEY (`profile_id`) REFERENCES `week9_user_profiles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `week9_users` WRITE;
/*!40000 ALTER TABLE `week9_users` DISABLE KEYS */;
/*!40000 ALTER TABLE `week9_users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

