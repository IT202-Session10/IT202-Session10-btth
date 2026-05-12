CREATE DATABASE ss10_cntt6;
USE ss10_cntt6;

CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT(CURRENT_TIME)
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(10),
    Record_Time DATETIME DEFAULT (CURRENT_TIME),
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

INSERT INTO Patients (Patient_ID, Full_Name, Admission_Time) 
VALUES 
('BN001', 'Nguyen Van A', '2026-05-10 08:30:00'),
('BN002', 'Tran Thi B', '2026-05-11 09:15:00'),
('BN003', 'Le Van C', DEFAULT),
('BN004', 'Pham Minh D', DEFAULT);

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time) 
VALUES 
('BN001', 75, '120/80', '2026-05-10 10:00:00'),
('BN001', 130, '140/90', '2026-05-12 14:00:00'), 
('BN002', 82, '115/75', '2026-05-11 11:30:00'),
('BN003', 45, '100/60', DEFAULT),     
('BN002', 80, '120/80', DEFAULT);
-- Thao tacs 2
CREATE INDEX idx_patient_record 
ON Vitals_Logs(Patient_ID, Record_Time DESC);
-- Thao tác 3
CREATE OR REPLACE VIEW ER_Dashboard_View AS
SELECT p.Patient_ID, p.Full_Name,
COALESCE(v.Heart_Rate, 'Pending') as Heart_Rate,
CASE
	WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
    ELSE 'STABLE'
END as Urgency_Level
FROM Patients AS p
LEFT JOIN (
	SELECT *
    FROM Vitals_Logs
    WHERE (Patient_ID, Record_Time) IN (
    -- Lấy ra bảng có hồ sơ bệnh nhân mới nhất
		SELECT Patient_ID, MAX(Record_Time)
        FROM Vitals_Logs
        GROUP BY Patient_ID
    )
)  as v
ON p.Patient_ID = v.Patient_ID;

SELECT * FROM ER_Dashboard_View;