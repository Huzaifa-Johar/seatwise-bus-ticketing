-- The author of this program is Muhammad Talal Tahir
-- The purpose of this program is to create indexes to speed up the data retrieval.

USE seatwise;
 
 -- Searching trips by route, status or departure time
 CREATE INDEX idx_trip_route_status_departure
 ON Trip (Route_ID, Trip_Status, Departure_Time);
 
 -- Searching passenger booking history.
 CREATE INDEX idx_booking_user_date
 ON Booking (User_ID, Booking_Date);
 
 -- Searching payments by booking and payment status.
 CREATE INDEX idx_payment_booking_status
 ON Payment (Booking_ID, Payment_Status);
 
 -- Searching tickets by trip and ticket status
 CREATE INDEX idx_ticket_trip_status
 ON Ticket (Trip_ID, Ticket_Status);
 
 -- Searching tickets by booking and ticket status.
 CREATE INDEX idx_ticket_booking_status
 ON Ticket (Booking_ID, Ticket_Status);