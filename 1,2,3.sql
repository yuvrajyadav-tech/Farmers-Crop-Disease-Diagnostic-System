
CREATE DATABASE IF NOT EXISTS crop_disease_db;
USE crop_disease_db;

-- 1. LOCATION
CREATE TABLE LOCATION (
    Location_ID INT AUTO_INCREMENT PRIMARY KEY,
    Village VARCHAR(80) NOT NULL,
    District VARCHAR(80) NOT NULL,
    State VARCHAR(60) NOT NULL,
    Postal_Code CHAR(6) NOT NULL,
    Latitude DECIMAL(9,6),
    Longitude DECIMAL(9,6),
    CHECK (Latitude BETWEEN -90 AND 90),
    CHECK (Longitude BETWEEN -180 AND 180),
    UNIQUE (Village, District, State, Postal_Code)
);

-- 2. FARMER
CREATE TABLE FARMER (
    Farmer_ID INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50),
    Phone VARCHAR(15) NOT NULL UNIQUE,
    Email VARCHAR(100) UNIQUE,
    Registration_Date DATE NOT NULL DEFAULT (CURRENT_DATE),
    Farmer_Type VARCHAR(30),
    Farmer_Status ENUM('Active','Inactive','Unverified')
        DEFAULT 'Unverified'
);

-- 3. FARM
CREATE TABLE FARM (
    Farm_ID INT AUTO_INCREMENT PRIMARY KEY,
    Farmer_ID INT NOT NULL,
    Location_ID INT NOT NULL,
    Farm_Name VARCHAR(100) NOT NULL,
    Area DECIMAL(10,2) NOT NULL,
    Land_Type VARCHAR(40),
    Ownership_Type VARCHAR(30),
    Irrigation_Type VARCHAR(40),
    Farm_Status ENUM('Active','Inactive','Abandoned')
        DEFAULT 'Active',
    CHECK (Area > 0),
    UNIQUE (Farm_ID, Farmer_ID),
    FOREIGN KEY (Farmer_ID) REFERENCES FARMER(Farmer_ID),
    FOREIGN KEY (Location_ID) REFERENCES LOCATION(Location_ID)
);

-- 4. CROP
CREATE TABLE CROP (
    Crop_ID INT AUTO_INCREMENT PRIMARY KEY,
    Crop_Name VARCHAR(80) NOT NULL UNIQUE,
    Crop_Type VARCHAR(40),
    Growing_Season VARCHAR(40),
    Description TEXT,
    Crop_Status ENUM('Active','Seasonal','Inactive')
        DEFAULT 'Active'
);

-- 5. CROP_VARIETY
CREATE TABLE CROP_VARIETY (
    Variety_ID INT AUTO_INCREMENT PRIMARY KEY,
    Crop_ID INT NOT NULL,
    Variety_Name VARCHAR(80) NOT NULL,
    Seed_Source VARCHAR(100),
    Description TEXT,
    UNIQUE (Crop_ID, Variety_Name),
    FOREIGN KEY (Crop_ID) REFERENCES CROP(Crop_ID)
);

-- 6. FARM_CROP (M:N)
CREATE TABLE FARM_CROP (
    Farm_ID INT NOT NULL,
    Crop_ID INT NOT NULL,
    Sowing_Date DATE NOT NULL,
    Harvest_Date DATE,
    Area_Cultivated DECIMAL(10,2) NOT NULL,
    Crop_Status ENUM('Active','Seasonal','Inactive')
        DEFAULT 'Active',
    PRIMARY KEY (Farm_ID, Crop_ID, Sowing_Date),
    CHECK (Area_Cultivated > 0),
    CHECK (Harvest_Date IS NULL OR Harvest_Date >= Sowing_Date),
    FOREIGN KEY (Farm_ID) REFERENCES FARM(Farm_ID),
    FOREIGN KEY (Crop_ID) REFERENCES CROP(Crop_ID)
);

-- 7. DISEASE
CREATE TABLE DISEASE (
    Disease_ID INT AUTO_INCREMENT PRIMARY KEY,
    Disease_Name VARCHAR(100) NOT NULL UNIQUE,
    Disease_Type VARCHAR(40),
    Description TEXT,
    Severity_Level ENUM('Low','Medium','High','Critical')
        DEFAULT 'Medium',
    Disease_Status ENUM('Active','Under_Review','Inactive')
        DEFAULT 'Active'
);

-- 8. SYMPTOM
CREATE TABLE SYMPTOM (
    Symptom_ID INT AUTO_INCREMENT PRIMARY KEY,
    Symptom_Name VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT,
    Symptom_Category VARCHAR(50)
);

-- 9. EXPERT
CREATE TABLE EXPERT (
    Expert_ID INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50),
    Phone VARCHAR(15) NOT NULL UNIQUE,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Specialization VARCHAR(100),
    Experience_Years TINYINT UNSIGNED DEFAULT 0,
    Expert_Status ENUM('Available','Busy','On_Leave','Inactive')
        DEFAULT 'Available',
    CHECK (Experience_Years <= 60)
);

-- 10. DISEASE_REPORT
CREATE TABLE DISEASE_REPORT (
    Report_ID INT AUTO_INCREMENT PRIMARY KEY,
    Farmer_ID INT NOT NULL,
    Farm_ID INT NOT NULL,
    Expert_ID INT NULL,
    Report_Date DATE NOT NULL DEFAULT (CURRENT_DATE),
    Symptoms_Description TEXT NOT NULL,
    Report_Status ENUM(
        'Submitted','Assigned','Under_Review',
        'Diagnosed','Resolved','Rejected','Closed'
    ) DEFAULT 'Submitted',
    Severity_Observed ENUM('Low','Medium','High','Critical')
        NOT NULL,
    Remarks TEXT,
    FOREIGN KEY (Farmer_ID) REFERENCES FARMER(Farmer_ID),
    FOREIGN KEY (Farm_ID, Farmer_ID)
        REFERENCES FARM(Farm_ID, Farmer_ID),
    FOREIGN KEY (Expert_ID) REFERENCES EXPERT(Expert_ID),
    CHECK (Report_Status <> 'Assigned' OR Expert_ID IS NOT NULL)
);

-- 11. REPORT_IMAGE
CREATE TABLE REPORT_IMAGE (
    Image_ID INT AUTO_INCREMENT PRIMARY KEY,
    Report_ID INT NOT NULL,
    Image_Reference VARCHAR(255) NOT NULL,
    Uploaded_On DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Report_ID) REFERENCES DISEASE_REPORT(Report_ID)
);

-- 12. REPORT_SYMPTOM (M:N)
CREATE TABLE REPORT_SYMPTOM (
    Report_ID INT NOT NULL,
    Symptom_ID INT NOT NULL,
    PRIMARY KEY (Report_ID, Symptom_ID),
    FOREIGN KEY (Report_ID) REFERENCES DISEASE_REPORT(Report_ID),
    FOREIGN KEY (Symptom_ID) REFERENCES SYMPTOM(Symptom_ID)
);

-- 13. REPORT_DISEASE (M:N)
CREATE TABLE REPORT_DISEASE (
    Report_ID INT NOT NULL,
    Disease_ID INT NOT NULL,
    PRIMARY KEY (Report_ID, Disease_ID),
    FOREIGN KEY (Report_ID) REFERENCES DISEASE_REPORT(Report_ID),
    FOREIGN KEY (Disease_ID) REFERENCES DISEASE(Disease_ID)
);

-- 14. DIAGNOSIS
CREATE TABLE DIAGNOSIS (
    Diagnosis_ID INT AUTO_INCREMENT PRIMARY KEY,
    Report_ID INT NOT NULL UNIQUE,
    Expert_ID INT NOT NULL,
    Disease_ID INT NOT NULL,
    Diagnosis_Date DATE NOT NULL DEFAULT (CURRENT_DATE),
    Diagnosis_Result TEXT NOT NULL,
    Confidence_Level DECIMAL(5,2) NOT NULL,
    Expert_Remarks TEXT,
    Diagnosis_Status ENUM('Pending','Confirmed','Inconclusive','Rejected')
        DEFAULT 'Pending',
    CHECK (Confidence_Level BETWEEN 0 AND 100),
    FOREIGN KEY (Report_ID) REFERENCES DISEASE_REPORT(Report_ID),
    FOREIGN KEY (Expert_ID) REFERENCES EXPERT(Expert_ID),
    FOREIGN KEY (Disease_ID) REFERENCES DISEASE(Disease_ID)
);

-- 15. TREATMENT_RECOMMENDATION
CREATE TABLE TREATMENT_RECOMMENDATION (
    Treatment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Disease_ID INT NOT NULL,
    Treatment_Name VARCHAR(100) NOT NULL,
    Description TEXT,
    Recommended_Dosage VARCHAR(100) NOT NULL,
    Application_Method VARCHAR(150) NOT NULL,
    Precautions TEXT NOT NULL,
    Treatment_Status ENUM('Active','Inactive') DEFAULT 'Active',
    FOREIGN KEY (Disease_ID) REFERENCES DISEASE(Disease_ID)
);

-- 16. DIAGNOSIS_TREATMENT (M:N)
CREATE TABLE DIAGNOSIS_TREATMENT (
    Diagnosis_ID INT NOT NULL,
    Treatment_ID INT NOT NULL,
    PRIMARY KEY (Diagnosis_ID, Treatment_ID),
    FOREIGN KEY (Diagnosis_ID) REFERENCES DIAGNOSIS(Diagnosis_ID),
    FOREIGN KEY (Treatment_ID)
        REFERENCES TREATMENT_RECOMMENDATION(Treatment_ID)
);

-- 17. FOLLOW_UP
CREATE TABLE FOLLOW_UP (
    FollowUp_ID INT AUTO_INCREMENT PRIMARY KEY,
    Report_ID INT NOT NULL,
    Expert_ID INT NOT NULL,
    Farmer_ID INT NOT NULL,
    FollowUp_Date DATE NOT NULL,
    Crop_Condition ENUM('Improved','Unchanged','Worsened','Recovered'),
    Farmer_Response TEXT,
    FollowUp_Status ENUM('Scheduled','Pending','Completed','Cancelled')
        DEFAULT 'Scheduled',
    Remarks TEXT,
    FOREIGN KEY (Report_ID) REFERENCES DISEASE_REPORT(Report_ID),
    FOREIGN KEY (Expert_ID) REFERENCES EXPERT(Expert_ID),
    FOREIGN KEY (Farmer_ID) REFERENCES FARMER(Farmer_ID),
    CHECK (FollowUp_Status <> 'Completed' OR Crop_Condition IS NOT NULL)
);

SHOW TABLES;
