USE seatwise;
-- Run statement by statement in Workbench.

-- Example 1: ROLLBACK undoes a booking that was not paid
START TRANSACTION;
INSERT INTO Booking (User_ID, Booking_Date, Total_Amount) VALUES (6, NOW(), 1800);
SET @b = LAST_INSERT_ID();
SELECT * FROM Booking WHERE Booking_ID = @b;   -- visible inside the transaction
ROLLBACK;
SELECT * FROM Booking WHERE Booking_ID = @b;   -- empty

-- Example 2: SAVEPOINT undoes only part of the work
START TRANSACTION;
UPDATE Trip SET Fare = Fare + 100 WHERE Trip_ID = 2;
SAVEPOINT after_first_change;
UPDATE Trip SET Fare = Fare + 500 WHERE Trip_ID = 3;
ROLLBACK TO SAVEPOINT after_first_change;
SELECT Trip_ID, Fare FROM Trip WHERE Trip_ID IN (2, 3);  -- only trip 2 changed
ROLLBACK;

-- Example 3: row lock so two users cannot work on the same trip at once
-- Session 1:
START TRANSACTION;
SELECT * FROM Trip WHERE Trip_ID = 2 FOR UPDATE;
-- Session 2 (second Workbench tab): the same SELECT now waits until session 1 ends
COMMIT;
