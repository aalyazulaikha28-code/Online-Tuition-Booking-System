-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: tuition_management
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admin`
--

DROP TABLE IF EXISTS `admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin` (
  `adminID` int NOT NULL AUTO_INCREMENT,
  `password` varchar(255) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phoneNo` varchar(20) DEFAULT NULL,
  `adminName` varchar(100) NOT NULL,
  PRIMARY KEY (`adminID`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin`
--

LOCK TABLES `admin` WRITE;
/*!40000 ALTER TABLE `admin` DISABLE KEYS */;
/*!40000 ALTER TABLE `admin` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `availability`
--

DROP TABLE IF EXISTS `availability`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `availability` (
  `availabilityID` int NOT NULL AUTO_INCREMENT,
  `tutorID` int NOT NULL,
  `availableDate` date NOT NULL,
  `startTime` time NOT NULL,
  `endTime` time NOT NULL,
  `subjectCode` int NOT NULL,
  PRIMARY KEY (`availabilityID`),
  KEY `tutorID` (`tutorID`),
  KEY `subjectCode` (`subjectCode`),
  CONSTRAINT `availability_ibfk_1` FOREIGN KEY (`tutorID`) REFERENCES `tutor` (`tutorID`),
  CONSTRAINT `availability_ibfk_2` FOREIGN KEY (`subjectCode`) REFERENCES `subject` (`subjectCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `availability`
--

LOCK TABLES `availability` WRITE;
/*!40000 ALTER TABLE `availability` DISABLE KEYS */;
/*!40000 ALTER TABLE `availability` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `booking`
--

DROP TABLE IF EXISTS `booking`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `booking` (
  `studentID` int NOT NULL,
  `tutorID` int NOT NULL,
  `bookingDate` date NOT NULL,
  `subjectCode` int NOT NULL,
  `availabilityID` int NOT NULL,
  `status` varchar(30) NOT NULL,
  PRIMARY KEY (`studentID`,`tutorID`,`bookingDate`,`subjectCode`),
  KEY `tutorID` (`tutorID`),
  KEY `subjectCode` (`subjectCode`),
  KEY `availabilityID` (`availabilityID`),
  CONSTRAINT `booking_ibfk_1` FOREIGN KEY (`studentID`) REFERENCES `student` (`studentID`),
  CONSTRAINT `booking_ibfk_2` FOREIGN KEY (`tutorID`) REFERENCES `tutor` (`tutorID`),
  CONSTRAINT `booking_ibfk_3` FOREIGN KEY (`subjectCode`) REFERENCES `subject` (`subjectCode`),
  CONSTRAINT `booking_ibfk_4` FOREIGN KEY (`availabilityID`) REFERENCES `availability` (`availabilityID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `booking`
--

LOCK TABLES `booking` WRITE;
/*!40000 ALTER TABLE `booking` DISABLE KEYS */;
/*!40000 ALTER TABLE `booking` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment`
--

DROP TABLE IF EXISTS `payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment` (
  `paymentID` int NOT NULL AUTO_INCREMENT,
  `studentID` int NOT NULL,
  `tutorID` int NOT NULL,
  `bookingDate` date NOT NULL,
  `subjectCode` int NOT NULL,
  `paymentDate` date DEFAULT NULL,
  `paymentStatus` varchar(30) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `adminID` int DEFAULT NULL,
  PRIMARY KEY (`paymentID`),
  KEY `studentID` (`studentID`,`tutorID`,`bookingDate`,`subjectCode`),
  KEY `fk_payment_admin` (`adminID`),
  CONSTRAINT `fk_payment_admin` FOREIGN KEY (`adminID`) REFERENCES `admin` (`adminID`),
  CONSTRAINT `payment_ibfk_1` FOREIGN KEY (`studentID`, `tutorID`, `bookingDate`, `subjectCode`) REFERENCES `booking` (`studentID`, `tutorID`, `bookingDate`, `subjectCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment`
--

LOCK TABLES `payment` WRITE;
/*!40000 ALTER TABLE `payment` DISABLE KEYS */;
/*!40000 ALTER TABLE `payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rating`
--

DROP TABLE IF EXISTS `rating`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rating` (
  `studentID` int NOT NULL,
  `tutorID` int NOT NULL,
  `bookingDate` date NOT NULL,
  `subjectCode` int NOT NULL,
  `comment` varchar(500) DEFAULT NULL,
  `score` decimal(2,1) NOT NULL,
  `ratingDate` date DEFAULT NULL,
  PRIMARY KEY (`studentID`,`tutorID`,`bookingDate`,`subjectCode`),
  CONSTRAINT `rating_ibfk_1` FOREIGN KEY (`studentID`, `tutorID`, `bookingDate`, `subjectCode`) REFERENCES `booking` (`studentID`, `tutorID`, `bookingDate`, `subjectCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rating`
--

LOCK TABLES `rating` WRITE;
/*!40000 ALTER TABLE `rating` DISABLE KEYS */;
/*!40000 ALTER TABLE `rating` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student`
--

DROP TABLE IF EXISTS `student`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student` (
  `studentID` int NOT NULL AUTO_INCREMENT,
  `studentName` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phoneNo` varchar(20) DEFAULT NULL,
  `formLevel` varchar(30) DEFAULT NULL,
  `schoolName` varchar(150) DEFAULT NULL,
  `adminID` int DEFAULT NULL,
  PRIMARY KEY (`studentID`),
  KEY `fk_student_admin` (`adminID`),
  CONSTRAINT `fk_student_admin` FOREIGN KEY (`adminID`) REFERENCES `admin` (`adminID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student`
--

LOCK TABLES `student` WRITE;
/*!40000 ALTER TABLE `student` DISABLE KEYS */;
/*!40000 ALTER TABLE `student` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subject`
--

DROP TABLE IF EXISTS `subject`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subject` (
  `subjectCode` int NOT NULL,
  `subjectName` varchar(100) NOT NULL,
  `category` varchar(50) DEFAULT NULL,
  `adminID` int DEFAULT NULL,
  PRIMARY KEY (`subjectCode`),
  KEY `fk_subject_admin` (`adminID`),
  CONSTRAINT `fk_subject_admin` FOREIGN KEY (`adminID`) REFERENCES `admin` (`adminID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subject`
--

LOCK TABLES `subject` WRITE;
/*!40000 ALTER TABLE `subject` DISABLE KEYS */;
/*!40000 ALTER TABLE `subject` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teaching_subject`
--

DROP TABLE IF EXISTS `teaching_subject`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teaching_subject` (
  `tutorID` int NOT NULL,
  `subjectCode` int NOT NULL,
  `teachingRate` decimal(10,2) NOT NULL,
  PRIMARY KEY (`tutorID`,`subjectCode`),
  KEY `subjectCode` (`subjectCode`),
  CONSTRAINT `teaching_subject_ibfk_1` FOREIGN KEY (`tutorID`) REFERENCES `tutor` (`tutorID`),
  CONSTRAINT `teaching_subject_ibfk_2` FOREIGN KEY (`subjectCode`) REFERENCES `subject` (`subjectCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teaching_subject`
--

LOCK TABLES `teaching_subject` WRITE;
/*!40000 ALTER TABLE `teaching_subject` DISABLE KEYS */;
/*!40000 ALTER TABLE `teaching_subject` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tutor`
--

DROP TABLE IF EXISTS `tutor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tutor` (
  `tutorID` int NOT NULL AUTO_INCREMENT,
  `icTutor` varchar(20) NOT NULL,
  `phoneNo` varchar(20) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `email` varchar(100) NOT NULL,
  `education` varchar(100) DEFAULT NULL,
  `experience` varchar(100) DEFAULT NULL,
  `university` varchar(150) DEFAULT NULL,
  `major` varchar(100) DEFAULT NULL,
  `adminID` int DEFAULT NULL,
  `tutorName` varchar(250) NOT NULL,
  PRIMARY KEY (`tutorID`),
  UNIQUE KEY `icTutor` (`icTutor`),
  KEY `fk_tutor_admin` (`adminID`),
  CONSTRAINT `fk_tutor_admin` FOREIGN KEY (`adminID`) REFERENCES `admin` (`adminID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tutor`
--

LOCK TABLES `tutor` WRITE;
/*!40000 ALTER TABLE `tutor` DISABLE KEYS */;
/*!40000 ALTER TABLE `tutor` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-22 11:59:56
