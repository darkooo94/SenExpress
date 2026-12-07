DROP DATABASE IF EXISTS senexpress_db;
CREATE DATABASE senexpress_db;
USE senexpress_db;

SELECT DATABASE() AS ActiveDatabase;

CREATE TABLE CUSTOMER (
    CustomerID INT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(20),
    City VARCHAR(50),
    Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT chk_customer_status CHECK (Status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED'))
);

CREATE TABLE DRIVER (
    DriverID INT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20),
    LicenseNumber VARCHAR(30) UNIQUE,
    Status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',
    CONSTRAINT chk_driver_status CHECK (Status IN ('AVAILABLE', 'ON_DELIVERY', 'INACTIVE'))
);

CREATE TABLE VEHICLE (
    VehicleID INT PRIMARY KEY,
    PlateNumber VARCHAR(20) UNIQUE,
    VehicleType VARCHAR(30),
    CapacityKg DECIMAL(8,2) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',
    CONSTRAINT chk_vehicle_capacity CHECK (CapacityKg > 0),
    CONSTRAINT chk_vehicle_status CHECK (Status IN ('AVAILABLE', 'IN_USE', 'MAINTENANCE'))
);

CREATE TABLE PARCEL (
    ParcelID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    Description VARCHAR(200) NOT NULL,
    WeightKg DECIMAL(6,2) NOT NULL,
    DestinationCity VARCHAR(50) NOT NULL,
    DeclaredValue DECIMAL(12,2) NOT NULL DEFAULT 0,
    ParcelStatus VARCHAR(20) NOT NULL DEFAULT 'REGISTERED',
    CONSTRAINT fk_parcel_customer FOREIGN KEY (CustomerID) REFERENCES CUSTOMER(CustomerID),
    CONSTRAINT chk_parcel_weight CHECK (WeightKg > 0),
    CONSTRAINT chk_parcel_value CHECK (DeclaredValue >= 0),
    CONSTRAINT chk_parcel_status CHECK (ParcelStatus IN ('REGISTERED', 'IN_TRANSIT', 'DELIVERED', 'CANCELLED'))
);

CREATE TABLE DELIVERY (
    DeliveryID INT PRIMARY KEY,
    ParcelID INT NOT NULL,
    DriverID INT NOT NULL,
    VehicleID INT NOT NULL,
    DispatchDate DATE NOT NULL,
    DeliveryDate DATE NULL,
    DeliveryStatus VARCHAR(20) NOT NULL DEFAULT 'IN_TRANSIT',
    CONSTRAINT fk_delivery_parcel FOREIGN KEY (ParcelID) REFERENCES PARCEL(ParcelID),
    CONSTRAINT fk_delivery_driver FOREIGN KEY (DriverID) REFERENCES DRIVER(DriverID),
    CONSTRAINT fk_delivery_vehicle FOREIGN KEY (VehicleID) REFERENCES VEHICLE(VehicleID),
    CONSTRAINT chk_delivery_status CHECK (DeliveryStatus IN ('DISPATCHED', 'IN_TRANSIT', 'DELIVERED', 'FAILED'))
);

CREATE TABLE PAYMENT (
    PaymentID INT PRIMARY KEY,
    ParcelID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentMethod VARCHAR(30) NOT NULL,
    CONSTRAINT fk_payment_parcel FOREIGN KEY (ParcelID) REFERENCES PARCEL(ParcelID),
    CONSTRAINT chk_payment_amount CHECK (Amount > 0),
    CONSTRAINT chk_payment_method CHECK (PaymentMethod IN ('CASH', 'MOBILE_MONEY', 'CARD'))
);

INSERT INTO CUSTOMER (CustomerID, FullName, Email, Phone, City, Status) VALUES
(1, 'Awa Diop', 'awa.diop@mail.sn', '770000001', 'Dakar', 'ACTIVE'),
(2, 'Moussa Fall', 'moussa.fall@mail.sn', '770000002', 'Thies', 'ACTIVE'),
(3, 'Fatou Sow', 'fatou.sow@mail.sn', '770000003', 'Dakar', 'ACTIVE'),
(4, 'Ibrahima Ba', 'ibrahima.ba@mail.sn', '770000004', 'Saint-Louis', 'ACTIVE'),
(5, 'Mariama Kane', 'mariama.kane@mail.sn', '770000005', 'Mbour', 'ACTIVE'),
(6, 'Cheikh Ndiaye', 'cheikh.ndiaye@mail.sn', '770000006', 'Dakar', 'INACTIVE'),
(7, 'Aissatou Sy', 'aissatou.sy@mail.sn', '770000007', 'Thies', 'ACTIVE'),
(8, 'Ousmane Gueye', 'ousmane.gueye@mail.sn', '770000008', 'Dakar', 'SUSPENDED');

INSERT INTO DRIVER (DriverID, FullName, Phone, LicenseNumber, Status) VALUES
(101, 'Mamadou Sarr', '780001101', 'DK001', 'AVAILABLE'),
(102, 'Khady Ba', '780001102', 'DK002', 'ON_DELIVERY'),
(103, 'Pape Ndiaye', '780001103', 'DK003', 'AVAILABLE'),
(104, 'Astou Fall', '780001104', 'DK004', 'AVAILABLE');

INSERT INTO VEHICLE (VehicleID, PlateNumber, VehicleType, CapacityKg, Status) VALUES
(201, 'DK-1001-AA', 'MOTORCYCLE', 30, 'AVAILABLE'),
(202, 'DK-2002-BB', 'VAN', 800, 'IN_USE'),
(203, 'TH-3003-CC', 'TRUCK', 5000, 'AVAILABLE'),
(204, 'DK-4004-DD', 'VAN', 1000, 'AVAILABLE');

INSERT INTO PARCEL (ParcelID, CustomerID, Description, WeightKg, DestinationCity, DeclaredValue, ParcelStatus) VALUES
(1001, 1, 'Documents', 2.0, 'Thies', 20000, 'IN_TRANSIT'),
(1002, 2, 'Electronics', 8.5, 'Dakar', 250000, 'REGISTERED'),
(1003, 3, 'Clothes', 5.0, 'Mbour', 75000, 'DELIVERED'),
(1004, 1, 'Spare Parts', 15.0, 'Saint-Louis', 180000, 'IN_TRANSIT'),
(1005, 4, 'Books', 12.0, 'Dakar', 60000, 'DELIVERED'),
(1006, 5, 'Food Package', 4.5, 'Dakar', 35000, 'REGISTERED'),
(1007, 7, 'Phone', 1.2, 'Dakar', 300000, 'DELIVERED'),
(1008, 3, 'Office Equipment', 25.0, 'Thies', 150000, 'REGISTERED'),
(1009, 8, 'Documents', 0.8, 'Dakar', 10000, 'REGISTERED');

INSERT INTO DELIVERY (DeliveryID, ParcelID, DriverID, VehicleID, DispatchDate, DeliveryDate, DeliveryStatus) VALUES
(5001, 1001, 102, 202, '2026-11-01', NULL, 'IN_TRANSIT'),
(5002, 1003, 101, 201, '2026-10-28', '2026-10-29', 'DELIVERED'),
(5003, 1004, 102, 202, '2026-11-02', NULL, 'IN_TRANSIT'),
(5004, 1005, 103, 203, '2026-10-30', '2026-11-01', 'DELIVERED'),
(5005, 1007, 104, 204, '2026-10-31', '2026-11-01', 'DELIVERED');

INSERT INTO PAYMENT (PaymentID, ParcelID, PaymentDate, Amount, PaymentMethod) VALUES
(9001, 1001, '2026-11-01', 7500, 'MOBILE_MONEY'),
(9002, 1003, '2026-10-28', 9000, 'CASH'),
(9003, 1004, '2026-11-02', 15000, 'CARD'),
(9004, 1005, '2026-10-30', 12000, 'MOBILE_MONEY'),
(9005, 1007, '2026-10-31', 6500, 'CASH');

SELECT * FROM CUSTOMER;
SELECT * FROM DRIVER;
SELECT * FROM VEHICLE;
SELECT * FROM PARCEL;
SELECT * FROM DELIVERY;
SELECT * FROM PAYMENT;

SELECT * FROM CUSTOMER;
SELECT FullName, City FROM CUSTOMER;
SELECT * FROM CUSTOMER WHERE City = 'Dakar';
SELECT * FROM CUSTOMER WHERE Status = 'ACTIVE';
SELECT * FROM CUSTOMER WHERE Status = 'ACTIVE' AND City = 'Dakar';
SELECT * FROM PARCEL WHERE WeightKg > 10;
SELECT * FROM PARCEL WHERE DeclaredValue > 100000;
SELECT * FROM PARCEL WHERE DestinationCity IN ('Dakar', 'Thies');
SELECT * FROM PARCEL WHERE ParcelStatus <> 'DELIVERED';
SELECT DISTINCT City FROM CUSTOMER;
SELECT * FROM PARCEL ORDER BY WeightKg DESC;
SELECT * FROM CUSTOMER ORDER BY FullName ASC;
SELECT * FROM PARCEL ORDER BY DeclaredValue DESC LIMIT 5;

SELECT * FROM DELIVERY WHERE DeliveryDate IS NULL;

SELECT * FROM DELIVERY WHERE DeliveryDate IS NOT NULL;

SELECT p.*
FROM PARCEL p
LEFT JOIN PAYMENT pay ON p.ParcelID = pay.ParcelID
WHERE pay.PaymentID IS NULL;

SELECT * FROM DELIVERY WHERE DeliveryDate IS NULL OR DeliveryStatus = 'IN_TRANSIT';

SELECT FullName FROM CUSTOMER WHERE City = 'Dakar';

SELECT ParcelID, Description FROM PARCEL WHERE WeightKg > 10;

SELECT Description, DestinationCity FROM PARCEL WHERE DeclaredValue > 100000;

SELECT c.FullName, p.Description
FROM CUSTOMER c
INNER JOIN PARCEL p ON c.CustomerID = p.CustomerID;

SELECT c.FullName, p.Description, d.DeliveryStatus
FROM CUSTOMER c
INNER JOIN PARCEL p ON c.CustomerID = p.CustomerID
INNER JOIN DELIVERY d ON p.ParcelID = d.ParcelID;

SELECT c.FullName AS CustomerName, p.Description, dr.FullName AS DriverName, v.PlateNumber
FROM CUSTOMER c
INNER JOIN PARCEL p ON c.CustomerID = p.CustomerID
INNER JOIN DELIVERY d ON p.ParcelID = d.ParcelID
INNER JOIN DRIVER dr ON d.DriverID = dr.DriverID
INNER JOIN VEHICLE v ON d.VehicleID = v.VehicleID;

SELECT * FROM DRIVER CROSS JOIN VEHICLE;

SELECT CUSTOMER.FullName, PARCEL.Description
FROM CUSTOMER
INNER JOIN PARCEL ON CUSTOMER.CustomerID = PARCEL.CustomerID;

SELECT PARCEL.Description, DELIVERY.DeliveryStatus
FROM PARCEL
INNER JOIN DELIVERY ON PARCEL.ParcelID = DELIVERY.ParcelID;

SELECT DELIVERY.*, DRIVER.FullName AS DriverName
FROM DELIVERY
INNER JOIN DRIVER ON DELIVERY.DriverID = DRIVER.DriverID;

SELECT DELIVERY.*, VEHICLE.PlateNumber
FROM DELIVERY
INNER JOIN VEHICLE ON DELIVERY.VehicleID = VEHICLE.VehicleID;

SELECT CUSTOMER.FullName AS CustomerName, PARCEL.Description, DRIVER.FullName AS DriverName
FROM CUSTOMER
INNER JOIN PARCEL ON CUSTOMER.CustomerID = PARCEL.CustomerID
INNER JOIN DELIVERY ON PARCEL.ParcelID = DELIVERY.ParcelID
INNER JOIN DRIVER ON DELIVERY.DriverID = DRIVER.DriverID;

SELECT CUSTOMER.FullName AS CustomerName, PARCEL.Description, DRIVER.FullName AS DriverName, VEHICLE.PlateNumber
FROM CUSTOMER
INNER JOIN PARCEL ON CUSTOMER.CustomerID = PARCEL.CustomerID
INNER JOIN DELIVERY ON PARCEL.ParcelID = DELIVERY.ParcelID
INNER JOIN DRIVER ON DELIVERY.DriverID = DRIVER.DriverID
INNER JOIN VEHICLE ON DELIVERY.VehicleID = VEHICLE.VehicleID;

SELECT c.FullName AS CustomerName, p.Description, dr.FullName AS DriverName, v.PlateNumber
FROM CUSTOMER c
INNER JOIN PARCEL p ON c.CustomerID = p.CustomerID
INNER JOIN DELIVERY d ON p.ParcelID = d.ParcelID
INNER JOIN DRIVER dr ON d.DriverID = dr.DriverID
INNER JOIN VEHICLE v ON d.VehicleID = v.VehicleID;

SELECT p.ParcelID, p.Description, pay.PaymentID, pay.Amount
FROM PARCEL p
LEFT JOIN PAYMENT pay ON p.ParcelID = pay.ParcelID;

SELECT City FROM CUSTOMER
UNION
SELECT DestinationCity FROM PARCEL;

SELECT City FROM CUSTOMER
UNION ALL
SELECT DestinationCity FROM PARCEL;

SELECT City FROM CUSTOMER
INTERSECT
SELECT DestinationCity FROM PARCEL;

SELECT City FROM CUSTOMER
EXCEPT
SELECT DestinationCity FROM PARCEL;

SELECT DISTINCT c.City
FROM CUSTOMER c
WHERE NOT EXISTS (
    SELECT 1
    FROM PARCEL p
    WHERE p.DestinationCity = c.City
);

SELECT * FROM CUSTOMER
WHERE CustomerID IN (SELECT CustomerID FROM PARCEL);

SELECT * FROM CUSTOMER c
WHERE EXISTS (
    SELECT 1 FROM PARCEL p WHERE p.CustomerID = c.CustomerID
);

SELECT * FROM CUSTOMER c
WHERE NOT EXISTS (
    SELECT 1 FROM PARCEL p WHERE p.CustomerID = c.CustomerID
);

SELECT * FROM PARCEL
WHERE ParcelID IN (SELECT ParcelID FROM PAYMENT);

SELECT * FROM PARCEL p
WHERE NOT EXISTS (
    SELECT 1 FROM PAYMENT pay WHERE pay.ParcelID = p.ParcelID
);

SELECT c.CustomerID, c.FullName, c.City
FROM CUSTOMER c
WHERE EXISTS (
    SELECT 1
    FROM PARCEL p
    WHERE p.CustomerID = c.CustomerID
);

SELECT CustomerID, FullName, Status FROM CUSTOMER WHERE CustomerID = 6;
UPDATE CUSTOMER SET Status = 'ACTIVE' WHERE CustomerID = 6;
SELECT CustomerID, FullName, Status FROM CUSTOMER WHERE CustomerID = 6;

SELECT ParcelID, Description, ParcelStatus FROM PARCEL WHERE ParcelID = 1002;
UPDATE PARCEL SET ParcelStatus = 'IN_TRANSIT' WHERE ParcelID = 1002;
SELECT ParcelID, Description, ParcelStatus FROM PARCEL WHERE ParcelID = 1002;

SELECT VehicleID, PlateNumber, Status FROM VEHICLE WHERE VehicleID = 204;
UPDATE VEHICLE SET Status = 'IN_USE' WHERE VehicleID = 204;
SELECT VehicleID, PlateNumber, Status FROM VEHICLE WHERE VehicleID = 204;

SELECT ParcelID, Description, DeclaredValue FROM PARCEL WHERE ParcelID = 1008;
UPDATE PARCEL SET DeclaredValue = 175000 WHERE ParcelID = 1008;
SELECT ParcelID, Description, DeclaredValue FROM PARCEL WHERE ParcelID = 1008;

INSERT INTO CUSTOMER (CustomerID, FullName, Email, Phone, City, Status)
VALUES (99, 'Temp Customer', 'temp@mail.sn', '779990099', 'Dakar', 'ACTIVE');

SELECT * FROM CUSTOMER WHERE CustomerID = 99;
DELETE FROM CUSTOMER WHERE CustomerID = 99;
SELECT * FROM CUSTOMER WHERE CustomerID = 99;

ALTER TABLE CUSTOMER ADD COLUMN Address VARCHAR(150);

ALTER TABLE PARCEL ADD COLUMN CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE DRIVER ADD COLUMN Email VARCHAR(100);

ALTER TABLE DRIVER ADD CONSTRAINT uq_driver_email UNIQUE (Email);

ALTER TABLE CUSTOMER MODIFY COLUMN Phone VARCHAR(25);

CREATE TABLE DELIVERY_NOTE (
    NoteID INT AUTO_INCREMENT PRIMARY KEY,
    DeliveryID INT NOT NULL,
    NoteText VARCHAR(255) NOT NULL,
    CONSTRAINT fk_note_delivery FOREIGN KEY (DeliveryID) REFERENCES DELIVERY(DeliveryID)
);

INSERT INTO DELIVERY_NOTE (DeliveryID, NoteText) VALUES
(5001, 'Customer requested call 15 minutes before arrival.'),
(5002, 'Left package at front reception desk with security.');

SELECT * FROM DELIVERY_NOTE;

START TRANSACTION;

INSERT INTO PARCEL (ParcelID, CustomerID, Description, WeightKg, DestinationCity, DeclaredValue, ParcelStatus)
VALUES (1010, 2, 'Medical Supplies', 6.0, 'Saint-Louis', 95000, 'IN_TRANSIT');

INSERT INTO DELIVERY (DeliveryID, ParcelID, DriverID, VehicleID, DispatchDate, DeliveryDate, DeliveryStatus)
VALUES (5006, 1010, 101, 201, '2026-11-05', NULL, 'IN_TRANSIT');

INSERT INTO PAYMENT (PaymentID, ParcelID, PaymentDate, Amount, PaymentMethod)
VALUES (9006, 1010, '2026-11-05', 11000, 'MOBILE_MONEY');

SELECT * FROM PARCEL WHERE ParcelID = 1010;
SELECT * FROM DELIVERY WHERE DeliveryID = 5006;
SELECT * FROM PAYMENT WHERE PaymentID = 9006;

COMMIT;

START TRANSACTION;

INSERT INTO PARCEL (ParcelID, CustomerID, Description, WeightKg, DestinationCity, DeclaredValue, ParcelStatus)
VALUES (1011, 4, 'Fragile Glassware', 9.0, 'Mbour', 120000, 'IN_TRANSIT');

INSERT INTO DELIVERY (DeliveryID, ParcelID, DriverID, VehicleID, DispatchDate, DeliveryDate, DeliveryStatus)
VALUES (5007, 1011, 104, 203, '2026-11-06', NULL, 'IN_TRANSIT');

ROLLBACK;

SELECT * FROM PARCEL WHERE ParcelID = 1011;
SELECT * FROM DELIVERY WHERE DeliveryID = 5007;

SELECT COUNT(*) AS TotalCustomers FROM CUSTOMER;
SELECT COUNT(*) AS TotalParcels FROM PARCEL;
SELECT COUNT(DISTINCT ParcelID) AS PaidParcels FROM PAYMENT;
SELECT ROUND(AVG(WeightKg), 2) AS AvgWeightKg FROM PARCEL;
SELECT MIN(WeightKg) AS MinWeightKg FROM PARCEL;
SELECT MAX(WeightKg) AS MaxWeightKg FROM PARCEL;
SELECT SUM(DeclaredValue) AS TotalDeclaredValue FROM PARCEL;
SELECT ROUND(AVG(Amount), 2) AS AvgPaymentAmount FROM PAYMENT;
SELECT COUNT(DISTINCT DestinationCity) AS DistinctDestinationCities FROM PARCEL;

SELECT City, COUNT(*) AS CustomerCount FROM CUSTOMER GROUP BY City;
SELECT DestinationCity, COUNT(*) AS ParcelCount FROM PARCEL GROUP BY DestinationCity;
SELECT DestinationCity, ROUND(AVG(WeightKg), 2) AS AvgWeightKg FROM PARCEL GROUP BY DestinationCity;
SELECT ParcelStatus, COUNT(*) AS ParcelCount FROM PARCEL GROUP BY ParcelStatus;
SELECT DriverID, COUNT(*) AS DeliveryCount FROM DELIVERY GROUP BY DriverID;
SELECT VehicleID, COUNT(*) AS DeliveryCount FROM DELIVERY GROUP BY VehicleID;

SELECT dr.DriverID, dr.FullName AS DriverName, COUNT(d.DeliveryID) AS NumberOfDeliveries
FROM DRIVER dr
LEFT JOIN DELIVERY d ON dr.DriverID = d.DriverID
GROUP BY dr.DriverID, dr.FullName;

SELECT v.VehicleID, v.PlateNumber, COUNT(d.DeliveryID) AS NumberOfDeliveries
FROM VEHICLE v
LEFT JOIN DELIVERY d ON v.VehicleID = d.VehicleID
GROUP BY v.VehicleID, v.PlateNumber;

SELECT c.CustomerID, c.FullName AS CustomerName, COUNT(p.ParcelID) AS NumberOfParcels
FROM CUSTOMER c
LEFT JOIN PARCEL p ON c.CustomerID = p.CustomerID
GROUP BY c.CustomerID, c.FullName;

SELECT
    c.CustomerID,
    c.FullName AS CustomerName,
    COUNT(p.ParcelID) AS ActualParcelCount,
    COUNT(*) AS CountStarComparison
FROM CUSTOMER c
LEFT JOIN PARCEL p ON c.CustomerID = p.CustomerID
GROUP BY c.CustomerID, c.FullName;

SELECT City, COUNT(*) AS CustomerCount
FROM CUSTOMER
GROUP BY City
HAVING COUNT(*) >= 2;

SELECT DestinationCity, COUNT(*) AS ParcelCount
FROM PARCEL
GROUP BY DestinationCity
HAVING COUNT(*) > 2;

SELECT dr.DriverID, dr.FullName, COUNT(d.DeliveryID) AS DeliveryCount
FROM DRIVER dr
INNER JOIN DELIVERY d ON dr.DriverID = d.DriverID
GROUP BY dr.DriverID, dr.FullName
HAVING COUNT(d.DeliveryID) >= 2;

SELECT c.CustomerID, c.FullName, COUNT(p.ParcelID) AS ParcelCount
FROM CUSTOMER c
INNER JOIN PARCEL p ON c.CustomerID = p.CustomerID
GROUP BY c.CustomerID, c.FullName
HAVING COUNT(p.ParcelID) >= 2;

SELECT DestinationCity, COUNT(*) AS HeavyParcelCount
FROM PARCEL
WHERE WeightKg > 2
GROUP BY DestinationCity
HAVING COUNT(*) >= 2;

SELECT ParcelID, Description, DeclaredValue
FROM PARCEL
WHERE DeclaredValue > (SELECT AVG(DeclaredValue) FROM PARCEL);

SELECT PaymentID, ParcelID, Amount
FROM PAYMENT
WHERE Amount > (SELECT AVG(Amount) FROM PAYMENT);

SELECT p1.ParcelID, p1.Description, p1.DestinationCity, p1.DeclaredValue
FROM PARCEL p1
WHERE p1.DeclaredValue > (
    SELECT AVG(p2.DeclaredValue)
    FROM PARCEL p2
    WHERE p2.DestinationCity = p1.DestinationCity
);

SELECT ROUND(AVG(dt.DeliveryCount), 2) AS AvgDeliveriesPerDriver
FROM (
    SELECT dr.DriverID, COUNT(d.DeliveryID) AS DeliveryCount
    FROM DRIVER dr
    LEFT JOIN DELIVERY d ON dr.DriverID = d.DriverID
    GROUP BY dr.DriverID
) dt;

WITH CustomerParcelCount AS (
    SELECT CustomerID, COUNT(*) AS ParcelCount
    FROM PARCEL
    GROUP BY CustomerID
)
SELECT c.FullName AS CustomerName, cpc.ParcelCount
FROM CUSTOMER c
INNER JOIN CustomerParcelCount cpc ON c.CustomerID = cpc.CustomerID
WHERE cpc.ParcelCount >= 2;

SELECT ParcelID, Description, DestinationCity, DeclaredValue
FROM PARCEL
WHERE DeclaredValue > ANY (
    SELECT DeclaredValue FROM PARCEL WHERE DestinationCity = 'Thies'
);

SELECT ParcelID, Description, DestinationCity, DeclaredValue
FROM PARCEL
WHERE DeclaredValue > ALL (
    SELECT DeclaredValue FROM PARCEL WHERE DestinationCity = 'Thies'
);

SELECT ParcelID, Description, DestinationCity, DeclaredValue
FROM PARCEL
WHERE DeclaredValue > (
    SELECT MAX(DeclaredValue) FROM PARCEL WHERE DestinationCity = 'Thies'
);

SELECT
    ParcelID,
    Description,
    WeightKg,
    CASE
        WHEN WeightKg < 2 THEN 'LIGHT'
        WHEN WeightKg BETWEEN 2 AND 10 THEN 'MEDIUM'
        ELSE 'HEAVY'
    END AS WeightCategory
FROM PARCEL;

SELECT
    ParcelID,
    ParcelStatus,
    CASE ParcelStatus
        WHEN 'REGISTERED' THEN 'Parcel registered at depot and awaiting dispatch'
        WHEN 'IN_TRANSIT' THEN 'Parcel is currently en route to destination'
        WHEN 'DELIVERED' THEN 'Parcel successfully delivered to recipient'
        ELSE 'Other status'
    END AS StatusDescription
FROM PARCEL;

SELECT
    SUM(CASE WHEN ParcelStatus = 'REGISTERED' THEN 1 ELSE 0 END) AS RegisteredCount,
    SUM(CASE WHEN ParcelStatus = 'IN_TRANSIT' THEN 1 ELSE 0 END) AS InTransitCount,
    SUM(CASE WHEN ParcelStatus = 'DELIVERED' THEN 1 ELSE 0 END) AS DeliveredCount
FROM PARCEL;

SELECT
    p.ParcelID,
    p.Description,
    COALESCE(pay.Amount, 0) AS PaymentAmountNumeric,
    COALESCE(CAST(pay.Amount AS CHAR), 'Not Paid') AS PaymentStatusLabel
FROM PARCEL p
LEFT JOIN PAYMENT pay ON p.ParcelID = pay.ParcelID;

SELECT
    SuccessfulDeliveries,
    TotalAttempts,
    (SuccessfulDeliveries * 100.0) / NULLIF(TotalAttempts, 0) AS CompletionRatePct
FROM (
    SELECT 5 AS SuccessfulDeliveries, 6 AS TotalAttempts
    UNION ALL
    SELECT 0 AS SuccessfulDeliveries, 0 AS TotalAttempts
) stats;

CREATE OR REPLACE VIEW DeliveryDetails AS
SELECT
    d.DeliveryID,
    p.ParcelID,
    c.FullName AS CustomerName,
    p.Description,
    dr.FullName AS DriverName,
    v.PlateNumber,
    p.DestinationCity,
    d.DeliveryStatus
FROM DELIVERY d
INNER JOIN PARCEL p ON d.ParcelID = p.ParcelID
INNER JOIN CUSTOMER c ON p.CustomerID = c.CustomerID
INNER JOIN DRIVER dr ON d.DriverID = dr.DriverID
INNER JOIN VEHICLE v ON d.VehicleID = v.VehicleID;

SELECT * FROM DeliveryDetails WHERE DestinationCity = 'Dakar';
SELECT * FROM DeliveryDetails WHERE DeliveryStatus = 'DELIVERED';
SELECT * FROM DeliveryDetails WHERE DriverName = 'Khady Ba';

ALTER TABLE DRIVER ADD COLUMN SupervisorID INT NULL,
ADD CONSTRAINT fk_driver_supervisor FOREIGN KEY (SupervisorID) REFERENCES DRIVER(DriverID);

UPDATE DRIVER SET SupervisorID = 101 WHERE DriverID IN (102, 103);
UPDATE DRIVER SET SupervisorID = 103 WHERE DriverID = 104;

SELECT
    emp.FullName AS DriverName,
    sup.FullName AS SupervisorName
FROM DRIVER emp
LEFT JOIN DRIVER sup ON emp.SupervisorID = sup.DriverID;

SELECT
    c.FullName AS CustomerName,
    p.Description AS ParcelDescription,
    p.DestinationCity,
    dr.FullName AS DriverName,
    v.PlateNumber,
    pay.Amount AS PaymentAmount,
    d.DeliveryStatus
FROM CUSTOMER c
INNER JOIN PARCEL p ON c.CustomerID = p.CustomerID
INNER JOIN DELIVERY d ON p.ParcelID = d.ParcelID
INNER JOIN DRIVER dr ON d.DriverID = dr.DriverID
INNER JOIN VEHICLE v ON d.VehicleID = v.VehicleID
LEFT JOIN PAYMENT pay ON p.ParcelID = pay.ParcelID
WHERE c.Status = 'ACTIVE'
  AND p.DeclaredValue > 100000;

SELECT CustomerID, FullName, Status FROM CUSTOMER WHERE CustomerID = 5;
SELECT DriverID, FullName, Status FROM DRIVER WHERE DriverID = 103 AND Status = 'AVAILABLE';
SELECT VehicleID, PlateNumber, Status FROM VEHICLE WHERE VehicleID = 203 AND Status = 'AVAILABLE';

START TRANSACTION;

INSERT INTO PARCEL (ParcelID, CustomerID, Description, WeightKg, DestinationCity, DeclaredValue, ParcelStatus)
VALUES (1012, 5, 'Commercial Merchandise', 7.5, 'Saint-Louis', 120000, 'IN_TRANSIT');

INSERT INTO DELIVERY (DeliveryID, ParcelID, DriverID, VehicleID, DispatchDate, DeliveryDate, DeliveryStatus)
VALUES (5008, 1012, 103, 203, '2026-11-07', NULL, 'IN_TRANSIT');

INSERT INTO PAYMENT (PaymentID, ParcelID, PaymentDate, Amount, PaymentMethod)
VALUES (9007, 1012, '2026-11-07', 10000, 'MOBILE_MONEY');

UPDATE DRIVER SET Status = 'ON_DELIVERY' WHERE DriverID = 103;
UPDATE VEHICLE SET Status = 'IN_USE' WHERE VehicleID = 203;

SELECT * FROM PARCEL WHERE ParcelID = 1012;
SELECT * FROM DELIVERY WHERE DeliveryID = 5008;
SELECT * FROM PAYMENT WHERE PaymentID = 9007;
SELECT DriverID, FullName, Status FROM DRIVER WHERE DriverID = 103;
SELECT VehicleID, PlateNumber, Status FROM VEHICLE WHERE VehicleID = 203;

COMMIT;

SELECT
    c.CustomerID,
    c.FullName,
    COUNT(p.ParcelID) AS TotalParcelsSent,
    SUM(p.DeclaredValue) AS TotalDeclaredValue,
    ROUND(AVG(p.WeightKg), 2) AS AverageParcelWeightKg
FROM CUSTOMER c
INNER JOIN PARCEL p ON c.CustomerID = p.CustomerID
WHERE c.CustomerID = 5
GROUP BY c.CustomerID, c.FullName;

SELECT DISTINCT DestinationCity
FROM PARCEL
WHERE CustomerID = 5;

SELECT
    p.ParcelID,
    p.Description,
    CASE WHEN pay.PaymentID IS NOT NULL THEN 'YES' ELSE 'NO' END AS IsPaid,
    pay.Amount AS PaidAmount,
    pay.PaymentMethod,
    dr.FullName AS AssignedDriver,
    v.PlateNumber AS AssignedVehicle,
    v.VehicleType
FROM PARCEL p
LEFT JOIN PAYMENT pay ON p.ParcelID = pay.ParcelID
INNER JOIN DELIVERY d ON p.ParcelID = d.ParcelID
INNER JOIN DRIVER dr ON d.DriverID = dr.DriverID
INNER JOIN VEHICLE v ON d.VehicleID = v.VehicleID
WHERE p.ParcelID = 1012;
