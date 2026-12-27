USE seatwise;

DROP FUNCTION IF EXISTS fn_refund_amount;
DROP PROCEDURE IF EXISTS sp_book_seats;
DROP PROCEDURE IF EXISTS sp_cancel_ticket;
DROP PROCEDURE IF EXISTS sp_cancel_trip;

DELIMITER $$

-- Refund policy: 24+ hours before departure = 100%, later = 50%, after departure = 0
CREATE FUNCTION fn_refund_amount(p_ticket_id INT, p_when DATETIME)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_price DECIMAL(10,2);
  DECLARE v_departure DATETIME;
  SELECT k.Ticket_Price, t.Departure_Time INTO v_price, v_departure
  FROM Ticket k JOIN Trip t ON t.Trip_ID = k.Trip_ID
  WHERE k.Ticket_ID = p_ticket_id;
  IF p_when >= v_departure THEN RETURN 0;
  ELSEIF TIMESTAMPDIFF(HOUR, p_when, v_departure) >= 24 THEN RETURN v_price;
  END IF;
  RETURN ROUND(v_price * 0.5, 2);
END$$

-- Books one or more seats: booking, tickets and payment succeed or fail together
-- p_passengers: '[{"seat_id": 41, "name": "Ali"}]'
CREATE PROCEDURE sp_book_seats(
  IN p_user_id INT, IN p_trip_id INT, IN p_passengers JSON,
  IN p_method VARCHAR(30), IN p_reference VARCHAR(50), OUT p_booking_id INT)
BEGIN
  DECLARE v_fare DECIMAL(10,2);
  DECLARE v_count INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  SELECT Fare INTO v_fare FROM Trip
  WHERE Trip_ID = p_trip_id AND Trip_Status = 'Scheduled' AND Departure_Time > NOW()
  FOR UPDATE;

  SET v_count = JSON_LENGTH(p_passengers);
  IF v_fare IS NULL OR v_count IS NULL OR v_count = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip unavailable or no seats selected';
  END IF;

  INSERT INTO Booking (User_ID, Booking_Date, Total_Amount)
  VALUES (p_user_id, NOW(), v_fare * v_count);
  SET p_booking_id = LAST_INSERT_ID();

  INSERT INTO Ticket (Booking_ID, Trip_ID, Seat_ID, Passenger_Name, Ticket_Price)
  SELECT p_booking_id, p_trip_id, j.seat_id, j.passenger, v_fare
  FROM JSON_TABLE(p_passengers, '$[*]' COLUMNS (
         seat_id INT PATH '$.seat_id',
         passenger VARCHAR(100) PATH '$.name')) AS j;

  INSERT INTO Payment (Booking_ID, Amount, Payment_Method, Transaction_Reference,
                       Payment_Date, Payment_Status)
  VALUES (p_booking_id, v_fare * v_count, p_method, p_reference, NOW(), 'Success');

  UPDATE Booking SET Booking_Status = 'Confirmed' WHERE Booking_ID = p_booking_id;
  COMMIT;
END$$

-- Cancels one ticket, records the refund and releases the seat
CREATE PROCEDURE sp_cancel_ticket(IN p_ticket_id INT, IN p_reason VARCHAR(255))
BEGIN
  DECLARE v_booking INT;
  DECLARE v_status VARCHAR(20);
  DECLARE v_departure DATETIME;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  SELECT k.Booking_ID, k.Ticket_Status, t.Departure_Time
  INTO v_booking, v_status, v_departure
  FROM Ticket k JOIN Trip t ON t.Trip_ID = k.Trip_ID
  WHERE k.Ticket_ID = p_ticket_id
  FOR UPDATE;

  IF v_status IS NULL OR v_status <> 'Active' OR v_departure <= NOW() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ticket cannot be cancelled';
  END IF;

  INSERT INTO Cancellation (Ticket_ID, Cancellation_Date, Reason, Refund_Amount)
  VALUES (p_ticket_id, NOW(), p_reason, fn_refund_amount(p_ticket_id, NOW()));
  UPDATE Ticket SET Ticket_Status = 'Cancelled' WHERE Ticket_ID = p_ticket_id;

  IF NOT EXISTS (SELECT 1 FROM Ticket WHERE Booking_ID = v_booking AND Ticket_Status = 'Active') THEN
    UPDATE Booking SET Booking_Status = 'Cancelled' WHERE Booking_ID = v_booking;
  END IF;
  COMMIT;
END$$

-- Admin cancels a scheduled trip: every active ticket gets a full refund
CREATE PROCEDURE sp_cancel_trip(IN p_trip_id INT)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  SELECT Trip_Status INTO v_status FROM Trip WHERE Trip_ID = p_trip_id FOR UPDATE;
  IF v_status IS NULL OR v_status <> 'Scheduled' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only a scheduled trip can be cancelled';
  END IF;

  INSERT INTO Cancellation (Ticket_ID, Cancellation_Date, Reason, Refund_Amount)
  SELECT Ticket_ID, NOW(), 'Trip cancelled by operator', Ticket_Price
  FROM Ticket WHERE Trip_ID = p_trip_id AND Ticket_Status = 'Active';

  UPDATE Ticket SET Ticket_Status = 'Cancelled'
  WHERE Trip_ID = p_trip_id AND Ticket_Status = 'Active';

  UPDATE Booking b SET b.Booking_Status = 'Cancelled'
  WHERE b.Booking_ID IN (SELECT Booking_ID FROM Ticket WHERE Trip_ID = p_trip_id)
    AND NOT EXISTS (SELECT 1 FROM Ticket k
                    WHERE k.Booking_ID = b.Booking_ID AND k.Ticket_Status = 'Active');

  UPDATE Trip SET Trip_Status = 'Cancelled' WHERE Trip_ID = p_trip_id;
  COMMIT;
END$$

DELIMITER ;
