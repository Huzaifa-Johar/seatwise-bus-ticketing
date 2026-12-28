-- The author of this program is Muhammad Talal Tahir
-- The purpose of this program is to create a view which shows all the details about a trip.

USE seatwise;

CREATE VIEW vw_trip_details AS 
SELECT t.Trip_ID, r.Source, r.Destination, r.Distance_KM, t.Departure_Time, t.Arrival_Time, t.Fare,
		t.Trip_Status, b.Registration_No, b.Bus_Type, b.capacity, d.Driver_Name, d.phone AS Driver_Phone,
        bo.Operator_Name
FROM Trip t	
JOIN Route r USING (Route_ID)
JOIN Bus b ON t.Bus_ID = b.Bus_ID
JOIN Driver d ON t.Driver_ID = d.Driver_ID
JOIN Bus_Operator bo ON b.Operator_ID = bo.Operator_ID;


-- The author of this program is Muhammad Talal Tahir.
-- The purpose of this program is to create a view which shows all the booking details.

USE seatwise;
CREATE VIEW vw_booking_details AS
SELECT b.Booking_ID, u.User_ID, u.Name AS Passenger_Name, u.Email, u.Phone, b.Booking_Date,
		b.Total_Amount, b.Booking_Status, 
        COALESCE(t.Ticket_Count, 0) AS Ticket_Count,
        COALESCE(t.Active_Tickets, 0) AS Active_Tickets, 
        COALESCE(p.Total_Paid, 0.00) AS Total_Paid,
        COALESCE(p.Payment_Count,0) AS Successful_Payments
FROM Booking b
JOIN User u USING (User_ID)
LEFT JOIN (SELECT Booking_ID, COUNT(*)  AS Ticket_Count, SUM(Ticket_Status = 'Active') AS Active_Tickets
			FROM Ticket
            GROUP BY Booking_ID) t ON b.Booking_ID = t.Booking_ID
LEFT JOIN (SELECT Booking_ID, Sum(Amount) AS Total_Paid, COUNT(*) AS Payment_Count
			FROM Payment
            WHERE Payment_Status = 'Success'
            GROUP BY Booking_ID) p ON b.Booking_ID = p.Booking_ID;


-- The author of this program is Muhammad Talal Tahir
-- The purpose of this program is to create a view which will help the administrators analyze the revenue.

USE seatwise;
CREATE VIEW vw_operator_revenue AS
SELECT bo.Operator_ID, bo.Operator_Name, COUNT(DISTINCT t.Trip_ID) AS Total_Trips,
		COUNT(DISTINCT tk.Ticket_ID) AS Total_Tickets,
        COUNT(DISTINCT	tk.Booking_ID) AS Total_Bookings,
        COALESCE(SUM(p.Total_Paid), 0.00) AS Total_Revenue
FROM Bus_Operator bo
LEFT JOIN Bus b USING (Operator_ID)
LEFT JOIN Trip t USING (Bus_ID)
LEFT JOIN Ticket tk ON t.Trip_ID = tk.Trip_ID AND tk.Ticket_Status = 'Active'
LEFT JOIN (SELECT Booking_ID, SUM(Amount) AS Total_Paid
			FROM Payment
			WHERE Payment_Status = 'Success'
			GROUP BY Booking_ID) p	ON tk.Booking_ID = p.Booking_ID

GROUP BY
    bo.Operator_ID,
    bo.Operator_Name;