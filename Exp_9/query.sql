DROP DATABASE IF EXISTS railway_db;
CREATE DATABASE railway_db;
USE railway_db;

CREATE TABLE RailwayBooking (
    BookingID INT AUTO_INCREMENT PRIMARY KEY,
    PNR VARCHAR(12) NOT NULL,
    PassengerName VARCHAR(80) NOT NULL,
    TrainNo INT NOT NULL,
    SourceStation VARCHAR(10) NOT NULL,
    DestStation VARCHAR(10) NOT NULL,
    JourneyDate DATE NOT NULL,
    CoachType VARCHAR(10) NOT NULL,
    Fare DECIMAL(8,2) NOT NULL,
    BookingStatus VARCHAR(15) NOT NULL
);

SET cte_max_recursion_depth = 10000;

INSERT INTO RailwayBooking (PNR, PassengerName, TrainNo, SourceStation, DestStation, JourneyDate, CoachType, Fare, BookingStatus)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 6000
)
SELECT
    CONCAT('PNR', LPAD(n, 7, '0')),
    CONCAT('Passenger_', n),
    ELT((n % 6) + 1, 12951, 12301, 12621, 12002, 22691, 12841),
    ELT((n % 5) + 1, 'NDLS', 'BCT', 'MAS', 'HWH', 'SBC'),
    ELT(((n + 2) % 5) + 1, 'NDLS', 'BCT', 'MAS', 'HWH', 'SBC'),
    DATE_ADD('2026-01-01', INTERVAL (n % 120) DAY),
    ELT((n % 4) + 1, 'SL', '3A', '2A', '1A'),
    450.00 + (n % 2500),
    ELT((n % 3) + 1, 'CONFIRMED', 'RAC', 'WL')
FROM seq;

SELECT COUNT(*) AS TotalBookings FROM RailwayBooking;

SET profiling = 1;

EXPLAIN SELECT * FROM RailwayBooking WHERE TrainNo = 12951;
SELECT COUNT(*) AS Q1_Matches FROM RailwayBooking WHERE TrainNo = 12951;

EXPLAIN SELECT BookingID, PNR, PassengerName, Fare
FROM RailwayBooking
WHERE SourceStation = 'NDLS' AND DestStation = 'MAS' AND JourneyDate = '2026-02-15';

SELECT BookingID, PNR, PassengerName, Fare
FROM RailwayBooking
WHERE SourceStation = 'NDLS' AND DestStation = 'MAS' AND JourneyDate = '2026-02-15';

CREATE INDEX idx_train_no ON RailwayBooking(TrainNo);
CREATE INDEX idx_route_date ON RailwayBooking(SourceStation, DestStation, JourneyDate);

ANALYZE TABLE RailwayBooking;

EXPLAIN SELECT * FROM RailwayBooking WHERE TrainNo = 12951;
SELECT COUNT(*) AS Q1_Matches_Indexed FROM RailwayBooking WHERE TrainNo = 12951;

EXPLAIN SELECT BookingID, PNR, PassengerName, Fare
FROM RailwayBooking
WHERE SourceStation = 'NDLS' AND DestStation = 'MAS' AND JourneyDate = '2026-02-15';

SELECT BookingID, PNR, PassengerName, Fare
FROM RailwayBooking
WHERE SourceStation = 'NDLS' AND DestStation = 'MAS' AND JourneyDate = '2026-02-15';

SHOW PROFILES;
