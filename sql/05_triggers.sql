USE seatwise;

DROP TRIGGER IF EXISTS trg_trip_no_overlap_insert;
DROP TRIGGER IF EXISTS trg_trip_no_overlap_update;
DROP TRIGGER IF EXISTS trg_ticket_validate;
DROP TRIGGER IF EXISTS trg_booking_needs_payment;

DELIMITER $$

-- A bus or driver cannot be on two trips at the same time
CREATE TRIGGER trg_trip_no_overlap_insert BEFORE INSERT ON Trip
FOR EACH ROW
BEGIN
  IF NEW.Trip_Status <> 'Cancelled' AND EXISTS (
       SELECT 1 FROM Trip
       WHERE Trip_Status <> 'Cancelled'
         AND (Bus_ID = NEW.Bus_ID OR Driver_ID = NEW.Driver_ID)
         AND NEW.Departure_Time < Arrival_Time AND NEW.Arrival_Time > Departure_Time) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bus or driver already has a trip at this time';
  END IF;
END$$

CREATE TRIGGER trg_trip_no_overlap_update BEFORE UPDATE ON Trip
FOR EACH ROW
BEGIN
  IF NEW.Trip_Status <> 'Cancelled' AND EXISTS (
       SELECT 1 FROM Trip
       WHERE Trip_ID <> OLD.Trip_ID AND Trip_Status <> 'Cancelled'
         AND (Bus_ID = NEW.Bus_ID OR Driver_ID = NEW.Driver_ID)
         AND NEW.Departure_Time < Arrival_Time AND NEW.Arrival_Time > Departure_Time) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bus or driver already has a trip at this time';
  END IF;
END$$

-- A ticket's seat must belong to the trip's bus, and the trip must be open
CREATE TRIGGER trg_ticket_validate BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1 FROM Trip t JOIN Seat s ON s.Bus_ID = t.Bus_ID
                 WHERE t.Trip_ID = NEW.Trip_ID AND s.Seat_ID = NEW.Seat_ID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat does not belong to the bus of this trip';
  END IF;
  IF (SELECT Trip_Status FROM Trip WHERE Trip_ID = NEW.Trip_ID) <> 'Scheduled' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip is not open for booking';
  END IF;
END$$

-- A booking is confirmed only after a successful payment
CREATE TRIGGER trg_booking_needs_payment BEFORE UPDATE ON Booking
FOR EACH ROW
BEGIN
  IF NEW.Booking_Status = 'Confirmed' AND OLD.Booking_Status <> 'Confirmed'
     AND NOT EXISTS (SELECT 1 FROM Payment
                     WHERE Booking_ID = NEW.Booking_ID AND Payment_Status = 'Success') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot confirm a booking without successful payment';
  END IF;
END$$

DELIMITER ;
