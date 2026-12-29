-- The author of this program is Muhammad Talal Tahir
-- The purpose of this program is to show how the queries are optimized using indices.

USE seatwise;

-- Trip search without composite index
EXPLAIN
SELECT *
FROM Trip IGNORE INDEX (idx_trip_route_status_departure)
WHERE Route_ID = 2
AND Trip_Status = 'Scheduled'
ORDER BY Departure_Time;

-- Trip search with composite index
EXPLAIN
SELECT *
FROM Trip
WHERE Route_ID = 2
AND Trip_Status = 'Scheduled'
ORDER BY Departure_Time;

-- Passenger booking history
EXPLAIN
SELECT *
FROM Booking
WHERE User_ID = 5
ORDER BY Booking_Date DESC;

-- Payment lookup
EXPLAIN
SELECT *
FROM Payment
WHERE Booking_ID = 3
AND Payment_Status = 'Success';