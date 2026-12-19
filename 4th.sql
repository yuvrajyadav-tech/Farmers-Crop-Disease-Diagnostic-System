
-- ============================================
-- FARMERS CROP DISEASE DIAGNOSTIC SYSTEM
-- COMPLETE DATABASE SETUP
-- ============================================

DROP DATABASE IF EXISTS crop_disease_system;

CREATE DATABASE crop_disease_system;

USE crop_disease_system;


-- ============================================
-- 1. FARMER
-- ============================================

CREATE TABLE Farmer (
    Farmer_ID INT PRIMARY KEY AUTO_INCREMENT,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Phone VARCHAR(20),
    Email VARCHAR(150) UNIQUE,
    Registration_Date DATE NOT NULL,
    Farmer_Type VARCHAR(30),
    Farmer_Status VARCHAR(30) DEFAULT 'Active'
);


-- ============================================
-- 2. LOCATION
-- ============================================

CREATE TABLE Location (
    Location_ID INT PRIMARY KEY AUTO_INCREMENT,
    Village VARCHAR(100),
    District VARCHAR(100),
    State VARCHAR(100),
    Postal_Code VARCHAR(10),
    Latitude DECIMAL(10,6),
    Longitude DECIMAL(10,6)
);


-- ============================================
-- 3. FARM
-- ============================================

CREATE TABLE Farm (
    Farm_ID INT PRIMARY KEY AUTO_INCREMENT,
    Farm_Name VARCHAR(120) NOT NULL,
    Farmer_ID INT NOT NULL,
    Location_ID INT NOT NULL,
    Area DECIMAL(10,2) NOT NULL,
    Land_Type VARCHAR(40),
    Ownership_Type VARCHAR(40),
    Irrigation_Type VARCHAR(40),
    Farm_Status VARCHAR(30) DEFAULT 'Active',

    FOREIGN KEY (Farmer_ID)
        REFERENCES Farmer(Farmer_ID),

    FOREIGN KEY (Location_ID)
        REFERENCES Location(Location_ID)
);


-- ============================================
-- 4. CROP
-- ============================================

CREATE TABLE Crop (
    Crop_ID INT PRIMARY KEY AUTO_INCREMENT,
    Crop_Name VARCHAR(100) NOT NULL,
    Crop_Type VARCHAR(50),
    Growing_Season VARCHAR(50),
    Description TEXT,
    Crop_Status VARCHAR(30) DEFAULT 'Active'
);


-- ============================================
-- 5. CROP VARIETY
-- ============================================

CREATE TABLE Crop_Variety (
    Variety_ID INT PRIMARY KEY AUTO_INCREMENT,
    Variety_Name VARCHAR(100) NOT NULL,
    Crop_ID INT NOT NULL,
    Seed_Source VARCHAR(100),
    Description TEXT,

    FOREIGN KEY (Crop_ID)
        REFERENCES Crop(Crop_ID)
);


-- ============================================
-- 6. FARM CROP
-- ============================================

CREATE TABLE Farm_Crop (
    Farm_ID INT,
    Crop_ID INT,
    Sowing_Date DATE,
    Harvest_Date DATE,
    Area_Cultivated DECIMAL(10,2),
    Crop_Status VARCHAR(30),

    PRIMARY KEY (Farm_ID, Crop_ID),

    FOREIGN KEY (Farm_ID)
        REFERENCES Farm(Farm_ID),

    FOREIGN KEY (Crop_ID)
        REFERENCES Crop(Crop_ID)
);


-- ============================================
-- 7. DISEASE
-- ============================================

CREATE TABLE Disease (
    Disease_ID INT PRIMARY KEY AUTO_INCREMENT,
    Disease_Name VARCHAR(100) NOT NULL,
    Disease_Type VARCHAR(50),
    Description TEXT,
    Severity_Level VARCHAR(30),
    Disease_Status VARCHAR(30) DEFAULT 'Active'
);


-- ============================================
-- 8. EXPERT
-- ============================================

CREATE TABLE Expert (
    Expert_ID INT PRIMARY KEY AUTO_INCREMENT,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Phone VARCHAR(20),
    Email VARCHAR(150) UNIQUE,
    Specialization VARCHAR(100),
    Experience_Years INT,
    Expert_Status VARCHAR(30) DEFAULT 'Active',

    CHECK (Experience_Years >= 0)
);


-- ============================================
-- 9. DISEASE REPORT
-- ============================================

CREATE TABLE Disease_Report (
    Report_ID INT PRIMARY KEY AUTO_INCREMENT,
    Farmer_ID INT NOT NULL,
    Farm_ID INT NOT NULL,
    Expert_ID INT NULL,
    Report_Date DATETIME,
    Symptoms_Description TEXT,
    Image_Reference VARCHAR(255),
    Report_Status VARCHAR(40) DEFAULT 'Pending',
    Severity_Observed VARCHAR(30),
    Remarks TEXT,

    FOREIGN KEY (Farmer_ID)
        REFERENCES Farmer(Farmer_ID),

    FOREIGN KEY (Farm_ID)
        REFERENCES Farm(Farm_ID),

    FOREIGN KEY (Expert_ID)
        REFERENCES Expert(Expert_ID)
);


-- ============================================
-- 10. SYMPTOM
-- ============================================

CREATE TABLE Symptom (
    Symptom_ID INT PRIMARY KEY AUTO_INCREMENT,
    Symptom_Name VARCHAR(100) NOT NULL,
    Description TEXT,
    Symptom_Category VARCHAR(100)
);


-- ============================================
-- 11. REPORT SYMPTOM
-- ============================================

CREATE TABLE Report_Symptom (
    Report_ID INT,
    Symptom_ID INT,
    Observation_Notes TEXT,

    PRIMARY KEY (Report_ID, Symptom_ID),

    FOREIGN KEY (Report_ID)
        REFERENCES Disease_Report(Report_ID),

    FOREIGN KEY (Symptom_ID)
        REFERENCES Symptom(Symptom_ID)
);


-- ============================================
-- 12. REPORT DISEASE
-- ============================================

CREATE TABLE Report_Disease (
    Report_ID INT,
    Disease_ID INT,
    Is_Primary_Suspect BOOLEAN DEFAULT FALSE,
    Notes TEXT,

    PRIMARY KEY (Report_ID, Disease_ID),

    FOREIGN KEY (Report_ID)
        REFERENCES Disease_Report(Report_ID),

    FOREIGN KEY (Disease_ID)
        REFERENCES Disease(Disease_ID)
);


-- ============================================
-- 13. DIAGNOSIS
-- ============================================

CREATE TABLE Diagnosis (
    Diagnosis_ID INT PRIMARY KEY AUTO_INCREMENT,
    Report_ID INT NOT NULL,
    Expert_ID INT NOT NULL,
    Disease_ID INT NOT NULL,
    Diagnosis_Date DATETIME,
    Diagnosis_Result VARCHAR(100),
    Confidence_Level DECIMAL(5,2),
    Expert_Remarks TEXT,
    Diagnosis_Status VARCHAR(40),

    FOREIGN KEY (Report_ID)
        REFERENCES Disease_Report(Report_ID),

    FOREIGN KEY (Expert_ID)
        REFERENCES Expert(Expert_ID),

    FOREIGN KEY (Disease_ID)
        REFERENCES Disease(Disease_ID),

    CHECK (Confidence_Level >= 0 AND Confidence_Level <= 100)
);


-- ============================================
-- 14. TREATMENT RECOMMENDATION
-- ============================================

CREATE TABLE Treatment_Recommendation (
    Treatment_ID INT PRIMARY KEY AUTO_INCREMENT,
    Disease_ID INT NOT NULL,
    Treatment_Name VARCHAR(150) NOT NULL,
    Description TEXT,
    Recommended_Dosage VARCHAR(100),
    Application_Method VARCHAR(100),
    Precautions TEXT,
    Treatment_Status VARCHAR(30) DEFAULT 'Active',

    FOREIGN KEY (Disease_ID)
        REFERENCES Disease(Disease_ID)
);


-- ============================================
-- 15. DIAGNOSIS TREATMENT
-- ============================================

CREATE TABLE Diagnosis_Treatment (
    Diagnosis_ID INT,
    Treatment_ID INT,
    Recommendation_Notes TEXT,

    PRIMARY KEY (Diagnosis_ID, Treatment_ID),

    FOREIGN KEY (Diagnosis_ID)
        REFERENCES Diagnosis(Diagnosis_ID),

    FOREIGN KEY (Treatment_ID)
        REFERENCES Treatment_Recommendation(Treatment_ID)
);


-- ============================================
-- 16. FOLLOW UP
-- ============================================

CREATE TABLE Follow_Up (
    FollowUp_ID INT PRIMARY KEY AUTO_INCREMENT,
    Report_ID INT NOT NULL,
    Expert_ID INT NOT NULL,
    Farmer_ID INT NOT NULL,
    FollowUp_Date DATETIME,
    Crop_Condition VARCHAR(100),
    Farmer_Response TEXT,
    FollowUp_Status VARCHAR(50),
    Remarks TEXT,

    FOREIGN KEY (Report_ID)
        REFERENCES Disease_Report(Report_ID),

    FOREIGN KEY (Expert_ID)
        REFERENCES Expert(Expert_ID),

    FOREIGN KEY (Farmer_ID)
        REFERENCES Farmer(Farmer_ID)
);


-- ============================================
-- INSERT SAMPLE DATA
-- ============================================


-- FARMER

INSERT INTO Farmer VALUES
(1, 'Aman', 'Singh', '9876500001',
 'aman@example.com', '2026-01-10', 'Individual', 'Active'),

(2, 'Rahul', 'Sharma', '9876500002',
 'rahul@example.com', '2026-02-15', 'Individual', 'Active');


-- LOCATION

INSERT INTO Location VALUES
(1, 'Kharar', 'SAS Nagar', 'Punjab',
 '140301', 30.746000, 76.647000),

(2, 'Mohali', 'SAS Nagar', 'Punjab',
 '160055', 30.704600, 76.717900);


-- FARM

INSERT INTO Farm VALUES
(1, 'Aman Farm', 1, 1, 5.50,
 'Agricultural', 'Owned', 'Drip', 'Active'),

(2, 'Rahul Farm', 2, 2, 8.00,
 'Agricultural', 'Owned', 'Canal', 'Active');


-- CROP

INSERT INTO Crop VALUES
(1, 'Wheat', 'Cereal', 'Rabi',
 'Wheat crop', 'Active'),

(2, 'Rice', 'Cereal', 'Kharif',
 'Rice crop', 'Active');


-- CROP VARIETY

INSERT INTO Crop_Variety VALUES
(1, 'HD-3086', 1, 'Certified Seeds',
 'High yielding wheat variety'),

(2, 'PR-126', 2, 'Punjab Seeds',
 'Rice variety');


-- FARM CROP

INSERT INTO Farm_Crop VALUES
(1, 1, '2026-11-01', NULL, 5.50, 'Growing'),

(2, 2, '2026-06-15', NULL, 8.00, 'Growing');


-- DISEASE

INSERT INTO Disease VALUES
(1, 'Leaf Rust', 'Fungal',
 'Fungal disease affecting wheat leaves',
 'Medium', 'Active'),

(2, 'Rice Blast', 'Fungal',
 'Fungal disease affecting rice plants',
 'High', 'Active');


-- EXPERT

INSERT INTO Expert VALUES
(1, 'Neha', 'Sharma', '9876500003',
 'neha@example.com', 'Crop Diseases', 5, 'Active'),

(2, 'Amit', 'Verma', '9876500004',
 'amit@example.com', 'Plant Pathology', 8, 'Active');


-- DISEASE REPORT

INSERT INTO Disease_Report VALUES
(1, 1, 1, 1, '2026-11-12 10:00:00',
 'Yellow spots on leaves',
 'image1.jpg', 'Assigned', 'Medium',
 'Sample report'),

(2, 1, 1, NULL, '2026-11-15 11:00:00',
 'Brown patches on leaves',
 'image2.jpg', 'Pending', 'High',
 'Awaiting expert assignment'),

(3, 2, 2, NULL, '2026-11-18 12:00:00',
 'Dark spots on rice leaves',
 'image3.jpg', 'Pending', 'High',
 'New disease report');


-- SYMPTOM

INSERT INTO Symptom VALUES
(1, 'Leaf spots', 'Spots on leaves', 'Visual'),

(2, 'Yellowing', 'Yellow leaves', 'Color'),

(3, 'Brown patches', 'Brown patches on leaves', 'Visual');


-- REPORT SYMPTOM

INSERT INTO Report_Symptom VALUES
(1, 1, 'Spots observed on lower leaves'),

(1, 2, 'Yellowing observed'),

(2, 3, 'Brown patches observed');


-- REPORT DISEASE

INSERT INTO Report_Disease VALUES
(1, 1, TRUE, 'Leaf rust suspected'),

(2, 1, TRUE, 'Possible leaf rust'),

(3, 2, TRUE, 'Rice blast suspected');


-- DIAGNOSIS

INSERT INTO Diagnosis VALUES
(1, 1, 1, 1, '2026-11-13 10:00:00',
 'Positive', 85, 'Leaf rust confirmed', 'Confirmed');


-- TREATMENT RECOMMENDATION

INSERT INTO Treatment_Recommendation VALUES
(1, 1, 'Fungicide guidance',
 'Recommended treatment for leaf rust',
 'As prescribed by expert',
 'Spraying',
 'Follow safety instructions',
 'Active'),

(2, 2, 'Rice blast management',
 'Recommended disease management',
 'As prescribed by expert',
 'Spraying',
 'Follow safety instructions',
 'Active');


-- DIAGNOSIS TREATMENT

INSERT INTO Diagnosis_Treatment VALUES
(1, 1, 'Apply only after expert confirmation');


-- FOLLOW UP

INSERT INTO Follow_Up VALUES
(1, 1, 1, 1, '2026-11-19 10:00:00',
 'Improved',
 'Farmer reported improvement',
 'Completed',
 'Regular monitoring advised');


-- ============================================
-- VERIFY DATABASE
-- ============================================

SHOW TABLES;

SELECT * FROM Farmer;
SELECT * FROM Location;
SELECT * FROM Farm;
SELECT * FROM Crop;
SELECT * FROM Crop_Variety;
SELECT * FROM Farm_Crop;
SELECT * FROM Disease;
SELECT * FROM Expert;
SELECT * FROM Disease_Report;
SELECT * FROM Symptom;
SELECT * FROM Report_Symptom;
SELECT * FROM Report_Disease;
SELECT * FROM Diagnosis;
SELECT * FROM Treatment_Recommendation;
SELECT * FROM Diagnosis_Treatment;
SELECT * FROM Follow_Up;

-- DATABASE SETUP COMPLETED










USE crop_disease_system;

DROP PROCEDURE IF EXISTS Cursor_Unassigned_Reports;
DELIMITER $$
CREATE PROCEDURE Cursor_Unassigned_Reports()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_report_id INT;
    DECLARE v_farmer_id INT;
    DECLARE v_farm_id INT;
    DECLARE v_report_date DATETIME;

    DECLARE report_cursor CURSOR FOR
        SELECT Report_ID, Farmer_ID, Farm_ID, Report_Date
        FROM Disease_Report
        WHERE Expert_ID IS NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN report_cursor;

    report_loop: LOOP
        FETCH report_cursor INTO v_report_id, v_farmer_id, v_farm_id, v_report_date;

        IF done = 1 THEN
            LEAVE report_loop;
        END IF;

        SELECT
            v_report_id AS Report_ID,
            v_farmer_id AS Farmer_ID,
            v_farm_id AS Farm_ID,
            v_report_date AS Report_Date;
    END LOOP;

    CLOSE report_cursor;
END$$
DELIMITER ;

CALL Cursor_Unassigned_Reports();

DROP PROCEDURE IF EXISTS Cursor_FollowUp_Records;
DELIMITER $$
CREATE PROCEDURE Cursor_FollowUp_Records()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_followup_id INT;
    DECLARE v_report_id INT;
    DECLARE v_farmer_id INT;
    DECLARE v_date DATETIME;
    DECLARE v_condition VARCHAR(100);
    DECLARE v_status VARCHAR(100);

    DECLARE followup_cursor CURSOR FOR
        SELECT FollowUp_ID, Report_ID, Farmer_ID, FollowUp_Date, Crop_Condition, FollowUp_Status
        FROM Follow_Up;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN followup_cursor;

    followup_loop: LOOP
        FETCH followup_cursor INTO v_followup_id, v_report_id, v_farmer_id, v_date, v_condition, v_status;

        IF done = 1 THEN
            LEAVE followup_loop;
        END IF;

        SELECT
            v_followup_id AS FollowUp_ID,
            v_report_id AS Report_ID,
            v_farmer_id AS Farmer_ID,
            v_date AS FollowUp_Date,
            v_condition AS Crop_Condition,
            v_status AS FollowUp_Status;
    END LOOP;

    CLOSE followup_cursor;
END$$
DELIMITER ;

CALL Cursor_FollowUp_Records();

DROP FUNCTION IF EXISTS fn_Farmer_Report_Count;
DELIMITER $$
CREATE FUNCTION fn_Farmer_Report_Count(p_farmer_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total INT DEFAULT 0;

    SELECT COUNT(*)
    INTO total
    FROM Disease_Report
    WHERE Farmer_ID = p_farmer_id;

    RETURN total;
END$$
DELIMITER ;

SELECT fn_Farmer_Report_Count(1) AS Total_Reports;

DROP FUNCTION IF EXISTS fn_Report_Diagnosis_Count;
DELIMITER $$
CREATE FUNCTION fn_Report_Diagnosis_Count(p_report_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total INT DEFAULT 0;

    SELECT COUNT(*)
    INTO total
    FROM Diagnosis
    WHERE Report_ID = p_report_id;

    RETURN total;
END$$
DELIMITER ;

SELECT fn_Report_Diagnosis_Count(1) AS Total_Diagnoses;

DROP TRIGGER IF EXISTS trg_Check_Report_Farmer;
DELIMITER $$
CREATE TRIGGER trg_Check_Report_Farmer
BEFORE INSERT ON Disease_Report
FOR EACH ROW
BEGIN
    DECLARE v_farmer_id INT;
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*), MAX(Farmer_ID)
    INTO v_count, v_farmer_id
    FROM Farm
    WHERE Farm_ID = NEW.Farm_ID;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Farm does not exist';
    ELSEIF v_farmer_id <> NEW.Farmer_ID THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Farmer does not own this farm';
    END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_Check_Diagnosis_Confidence;
DELIMITER $$
CREATE TRIGGER trg_Check_Diagnosis_Confidence
BEFORE INSERT ON Diagnosis
FOR EACH ROW
BEGIN
    IF NEW.Confidence_Level < 0 OR NEW.Confidence_Level > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Confidence must be between 0 and 100';
    END IF;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS Assign_Expert;
DELIMITER $$
CREATE PROCEDURE Assign_Expert(
    IN p_report_id INT,
    IN p_expert_id INT
)
BEGIN
    DECLARE v_report_count INT DEFAULT 0;
    DECLARE v_expert_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_report_count
    FROM Disease_Report
    WHERE Report_ID = p_report_id;

    SELECT COUNT(*)
    INTO v_expert_count
    FROM Expert
    WHERE Expert_ID = p_expert_id;

    IF v_report_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Report not found';
    ELSEIF v_expert_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Expert not found';
    ELSE
        UPDATE Disease_Report
        SET Expert_ID = p_expert_id,
            Report_Status = 'Assigned'
        WHERE Report_ID = p_report_id;
    END IF;

    COMMIT;
END$$
DELIMITER ;

CALL Assign_Expert(2, 1);

DROP PROCEDURE IF EXISTS Add_FollowUp;
DELIMITER $$
CREATE PROCEDURE Add_FollowUp(
    IN p_report_id INT,
    IN p_expert_id INT,
    IN p_farmer_id INT,
    IN p_followup_date DATETIME,
    IN p_crop_condition VARCHAR(100),
    IN p_farmer_response VARCHAR(255),
    IN p_followup_status VARCHAR(100),
    IN p_remarks VARCHAR(255)
)
BEGIN
    DECLARE v_report_count INT DEFAULT 0;
    DECLARE v_expert_count INT DEFAULT 0;
    DECLARE v_farmer_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_report_count
    FROM Disease_Report
    WHERE Report_ID = p_report_id;

    SELECT COUNT(*)
    INTO v_expert_count
    FROM Expert
    WHERE Expert_ID = p_expert_id;

    SELECT COUNT(*)
    INTO v_farmer_count
    FROM Disease_Report
    WHERE Report_ID = p_report_id
    AND Farmer_ID = p_farmer_id;

    IF v_report_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Report not found';
    ELSEIF v_expert_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Expert not found';
    ELSEIF v_farmer_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Farmer does not belong to this report';
    ELSE
        INSERT INTO Follow_Up
        (
            Report_ID,
            Expert_ID,
            Farmer_ID,
            FollowUp_Date,
            Crop_Condition,
            Farmer_Response,
            FollowUp_Status,
            Remarks
        )
        VALUES
        (
            p_report_id,
            p_expert_id,
            p_farmer_id,
            p_followup_date,
            p_crop_condition,
            p_farmer_response,
            p_followup_status,
            p_remarks
        );
    END IF;

    COMMIT;
END$$
DELIMITER ;

CALL Add_FollowUp(
    1,
    1,
    1,
    NOW(),
    'Improved',
    'Farmer reported improvement',
    'Completed',
    'Regular monitoring advised'
);

SHOW PROCEDURE STATUS WHERE Db = 'crop_disease_system';
SHOW FUNCTION STATUS WHERE Db = 'crop_disease_system';
SHOW TRIGGERS FROM crop_disease_system;

