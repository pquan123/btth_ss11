CREATE DATABASE Session10_6;
USE Session10_6;
CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(10),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

CREATE INDEX idx_patient_time 
ON Vitals_Logs (Patient_ID, Record_Time DESC);

CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,

    COALESCE(v.Heart_Rate, 'Pending') AS Heart_Rate,
    COALESCE(v.Blood_Pressure, 'Pending') AS Blood_Pressure,
    v.Record_Time,

    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        WHEN v.Heart_Rate IS NULL THEN 'UNKNOWN'
        ELSE 'STABLE'
    END AS Urgency_Level

FROM Patients p

LEFT JOIN (
    SELECT v1.*
    FROM Vitals_Logs v1
    INNER JOIN (
        SELECT Patient_ID, MAX(Record_Time) AS Latest_Time
        FROM Vitals_Logs
        GROUP BY Patient_ID
    ) v2 
    ON v1.Patient_ID = v2.Patient_ID 
    AND v1.Record_Time = v2.Latest_Time
) v
ON p.Patient_ID = v.Patient_ID;

INSERT INTO Patients VALUES 
('BN001', 'Nguyen Van A', NOW()),
('BN002', 'Tran Thi B', NOW());


INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure)
VALUES 
('BN001', 130, '140/90'),
('BN001', 80, '120/80'),
('BN002', 45, '90/60');

SELECT * FROM ER_Dashboard_View;

UPDATE ER_Dashboard_View
SET Heart_Rate = 100
WHERE Patient_ID = 'BN001';