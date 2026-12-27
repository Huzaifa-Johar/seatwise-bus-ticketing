-- Load schema, seed, then sql/05 and sql/06 first. Reload schema and seed afterwards.
-- Run with "continue on error" (mysql --force): tests marked FAILS must raise an error.
USE seatwise;

INSERT INTO Trip (Bus_ID, Route_ID, Driver_ID, Departure_Time, Arrival_Time, Fare)
VALUES (2, 2, 2, NOW() + INTERVAL 30 DAY, NOW() + INTERVAL 30 DAY + INTERVAL 4 HOUR, 1800);
SET @trip = LAST_INSERT_ID();

-- T1: FAILS, overlapping trip for the same bus
INSERT INTO Trip (Bus_ID, Route_ID, Driver_ID, Departure_Time, Arrival_Time, Fare)
VALUES (2, 3, 3, NOW() + INTERVAL 30 DAY + INTERVAL 1 HOUR, NOW() + INTERVAL 30 DAY + INTERVAL 3 HOUR, 900);

-- T2: book two seats
CALL sp_book_seats(1, @trip, '[{"seat_id":41,"name":"Ali Raza"},{"seat_id":42,"name":"Sara Ali"}]',
                   'Card', 'TEST-001', @booking);
SELECT * FROM Ticket WHERE Booking_ID = @booking;

-- T3: FAILS, seat 41 is already sold
CALL sp_book_seats(2, @trip, '[{"seat_id":41,"name":"Sana Khan"}]', 'Card', 'TEST-002', @b2);

-- T4: FAILS, seat 1 belongs to another bus
CALL sp_book_seats(2, @trip, '[{"seat_id":1,"name":"Sana Khan"}]', 'Card', 'TEST-003', @b3);

-- T5: cancel one ticket (full refund), then rebook the released seat
SET @ticket = (SELECT Ticket_ID FROM Ticket WHERE Booking_ID = @booking AND Seat_ID = 41);
CALL sp_cancel_ticket(@ticket, 'Change of plans');
SELECT * FROM Cancellation WHERE Ticket_ID = @ticket;
CALL sp_book_seats(2, @trip, '[{"seat_id":41,"name":"Sana Khan"}]', 'Wallet', 'TEST-004', @b4);

-- T6: FAILS, booking 13 has only a failed payment
UPDATE Booking SET Booking_Status = 'Confirmed' WHERE Booking_ID = 13;

-- T7: cancel the whole trip
CALL sp_cancel_trip(@trip);
SELECT Ticket_ID, Ticket_Status FROM Ticket WHERE Trip_ID = @trip;

-- Expected: 0 rows (failed calls left nothing behind)
SELECT * FROM Payment WHERE Transaction_Reference IN ('TEST-002', 'TEST-003');
