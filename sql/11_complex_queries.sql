-- SeatWise - Complex SQL Queries
-- Run after schema_seatwise.sql, seed_seatwise.sql, 05_triggers.sql,
-- 06_functions_procedures.sql, 08_views.sql and 09_indexes.sql.

USE seatwise;

-- ============================================================================
-- Q1. Search scheduled trips by source, destination and date, with free seats
--     (uses the vw_trip_details view and a correlated subquery)
-- ============================================================================
SELECT v.Trip_ID,
       v.Source,
       v.Destination,
       v.Departure_Time,
       v.Arrival_Time,
       v.Fare,
       v.Bus_Type,
       v.Operator_Name,
       v.Capacity,
       v.Capacity - (
           SELECT COUNT(*)
           FROM Ticket tk
           WHERE tk.Trip_ID = v.Trip_ID
             AND tk.Ticket_Status = 'Active'
       ) AS Free_Seats
FROM vw_trip_details v
WHERE v.Source = 'Lahore'
  AND v.Destination = 'Islamabad'
  AND v.Trip_Status = 'Scheduled'
  AND DATE(v.Departure_Time) = '2027-01-11'
ORDER BY v.Departure_Time;


-- ============================================================================
-- Q2. Available seats for a given trip (NOT EXISTS on active tickets)
-- ============================================================================
SELECT s.Seat_ID,
       s.Seat_Number,
       s.Seat_Type
FROM Seat s
JOIN Trip t ON t.Bus_ID = s.Bus_ID
WHERE t.Trip_ID = 1
  AND NOT EXISTS (
      SELECT 1
      FROM Ticket tk
      WHERE tk.Trip_ID = t.Trip_ID
        AND tk.Seat_ID = s.Seat_ID
        AND tk.Ticket_Status = 'Active'
  )
ORDER BY s.Seat_Number;


-- ============================================================================
-- Q3. Occupancy percentage per scheduled trip
-- ============================================================================
SELECT t.Trip_ID,
       r.Source,
       r.Destination,
       b.Capacity AS Total_Seats,
       COUNT(tk.Ticket_ID) AS Seats_Sold,
       ROUND(100.0 * COUNT(tk.Ticket_ID) / b.Capacity, 2) AS Occupancy_Pct
FROM Trip t
JOIN Route r ON r.Route_ID = t.Route_ID
JOIN Bus b ON b.Bus_ID = t.Bus_ID
LEFT JOIN Ticket tk ON tk.Trip_ID = t.Trip_ID
                   AND tk.Ticket_Status = 'Active'
WHERE t.Trip_Status = 'Scheduled'
GROUP BY t.Trip_ID, r.Source, r.Destination, b.Capacity
ORDER BY Occupancy_Pct DESC, t.Trip_ID;


-- ============================================================================
-- Q4. Revenue per trip from successful payments
--     (each payment is counted once per trip even when a booking has
--      multiple tickets; a trip with no payment shows 0.00)
-- ============================================================================
SELECT t.Trip_ID,
       r.Source,
       r.Destination,
       bo.Operator_Name,
       COALESCE(SUM(rev.Amount), 0.00) AS Revenue
FROM Trip t
JOIN Route r ON r.Route_ID = t.Route_ID
JOIN Bus b ON b.Bus_ID = t.Bus_ID
JOIN Bus_Operator bo ON bo.Operator_ID = b.Operator_ID
LEFT JOIN (
    SELECT DISTINCT tk.Trip_ID, p.Payment_ID, p.Amount
    FROM Ticket tk
    JOIN Payment p ON p.Booking_ID = tk.Booking_ID
    WHERE p.Payment_Status = 'Success'
) rev ON rev.Trip_ID = t.Trip_ID
GROUP BY t.Trip_ID, r.Source, r.Destination, bo.Operator_Name
ORDER BY Revenue DESC, t.Trip_ID;


-- ============================================================================
-- Q5. Revenue and tickets by operator and route (CTEs + joins)
-- ============================================================================
WITH trip_revenue AS (
    SELECT tk.Trip_ID, SUM(p.Amount) AS Revenue
    FROM (SELECT DISTINCT Trip_ID, Booking_ID FROM Ticket) tk
    JOIN Payment p ON p.Booking_ID = tk.Booking_ID
                  AND p.Payment_Status = 'Success'
    GROUP BY tk.Trip_ID
),
trip_sales AS (
    SELECT Trip_ID, COUNT(*) AS Tickets_Sold
    FROM Ticket
    GROUP BY Trip_ID
)
SELECT bo.Operator_Name,
       r.Source,
       r.Destination,
       COUNT(t.Trip_ID) AS Trips_Operated,
       COALESCE(SUM(ts.Tickets_Sold), 0) AS Tickets_Sold,
       COALESCE(SUM(tr.Revenue), 0.00) AS Revenue
FROM Bus_Operator bo
JOIN Bus b ON b.Operator_ID = bo.Operator_ID
LEFT JOIN Trip t ON t.Bus_ID = b.Bus_ID
LEFT JOIN Route r ON r.Route_ID = t.Route_ID
LEFT JOIN trip_sales ts ON ts.Trip_ID = t.Trip_ID
LEFT JOIN trip_revenue tr ON tr.Trip_ID = t.Trip_ID
GROUP BY bo.Operator_ID, bo.Operator_Name, r.Route_ID, r.Source, r.Destination
ORDER BY Revenue DESC, bo.Operator_Name;


-- ============================================================================
-- Q6. Top 5 routes by tickets sold and revenue
-- ============================================================================
WITH trip_revenue AS (
    SELECT tk.Trip_ID, SUM(p.Amount) AS Revenue
    FROM (SELECT DISTINCT Trip_ID, Booking_ID FROM Ticket) tk
    JOIN Payment p ON p.Booking_ID = tk.Booking_ID
                  AND p.Payment_Status = 'Success'
    GROUP BY tk.Trip_ID
),
trip_sales AS (
    SELECT Trip_ID, COUNT(*) AS Tickets_Sold
    FROM Ticket
    GROUP BY Trip_ID
),
route_stats AS (
    SELECT r.Route_ID,
           r.Source,
           r.Destination,
           COUNT(t.Trip_ID) AS Total_Trips,
           COALESCE(SUM(ts.Tickets_Sold), 0) AS Tickets_Sold,
           COALESCE(SUM(tr.Revenue), 0.00) AS Revenue
    FROM Route r
    LEFT JOIN Trip t ON t.Route_ID = r.Route_ID
    LEFT JOIN trip_sales ts ON ts.Trip_ID = t.Trip_ID
    LEFT JOIN trip_revenue tr ON tr.Trip_ID = t.Trip_ID
    GROUP BY r.Route_ID, r.Source, r.Destination
)
SELECT Route_ID, Source, Destination, Total_Trips, Tickets_Sold, Revenue
FROM route_stats
ORDER BY Tickets_Sold DESC, Revenue DESC, Route_ID
LIMIT 5;


-- ============================================================================
-- Q7. Booking history for a user with trip, route, seat and payment details
--     (change u.User_ID = 1 to the user being viewed)
-- ============================================================================
SELECT b.Booking_ID,
       b.Booking_Date,
       b.Booking_Status,
       b.Total_Amount,
       t.Trip_ID,
       CONCAT(r.Source, ' -> ', r.Destination) AS Route,
       t.Departure_Time,
       tk.Ticket_ID,
       tk.Passenger_Name,
       s.Seat_Number,
       tk.Ticket_Price,
       tk.Ticket_Status,
       p.Payment_Method,
       p.Transaction_Reference,
       p.Amount AS Paid_Amount,
       p.Payment_Status
FROM Booking b
JOIN `User` u ON u.User_ID = b.User_ID
JOIN Ticket tk ON tk.Booking_ID = b.Booking_ID
JOIN Trip t ON t.Trip_ID = tk.Trip_ID
JOIN Route r ON r.Route_ID = t.Route_ID
JOIN Seat s ON s.Seat_ID = tk.Seat_ID
LEFT JOIN Payment p ON p.Booking_ID = b.Booking_ID
WHERE u.User_ID = 1
ORDER BY b.Booking_Date DESC, tk.Ticket_ID;


-- ============================================================================
-- Q8. Cancellations report: refunds by reason with a grand-total row
--     (GROUP BY ... WITH ROLLUP)
-- ============================================================================
SELECT COALESCE(c.Reason, 'ALL REASONS') AS Reason,
       COUNT(*) AS Cancelled_Tickets,
       SUM(c.Refund_Amount) AS Total_Refund,
       SUM(CASE WHEN c.Refund_Status = 'Paid' THEN c.Refund_Amount ELSE 0 END) AS Refund_Paid,
       SUM(CASE WHEN c.Refund_Status = 'Pending' THEN c.Refund_Amount ELSE 0 END) AS Refund_Pending
FROM Cancellation c
GROUP BY c.Reason WITH ROLLUP;


-- ============================================================================
-- Q9. Passengers with at least two bookings: total bookings, cancellations
--     and total amount paid (GROUP BY ... HAVING + correlated subquery)
-- ============================================================================
SELECT u.User_ID,
       u.Name,
       COUNT(DISTINCT b.Booking_ID) AS Total_Bookings,
       COUNT(DISTINCT CASE WHEN b.Booking_Status = 'Cancelled' THEN b.Booking_ID END) AS Cancelled_Bookings,
       COUNT(DISTINCT CASE WHEN tk.Ticket_Status = 'Cancelled' THEN tk.Ticket_ID END) AS Cancelled_Tickets,
       (
           SELECT COALESCE(SUM(p.Amount), 0.00)
           FROM Payment p
           JOIN Booking b2 ON b2.Booking_ID = p.Booking_ID
           WHERE b2.User_ID = u.User_ID
             AND p.Payment_Status = 'Success'
       ) AS Total_Paid
FROM `User` u
JOIN Booking b ON b.User_ID = u.User_ID
LEFT JOIN Ticket tk ON tk.Booking_ID = b.Booking_ID
GROUP BY u.User_ID, u.Name
HAVING COUNT(DISTINCT b.Booking_ID) >= 2
ORDER BY Total_Paid DESC, Total_Bookings DESC;


-- ============================================================================
-- Q10. Driver workload: scheduled trips, first departure and last arrival
-- ============================================================================
SELECT d.Driver_ID,
       d.Driver_Name,
       d.Driver_Status,
       bo.Operator_Name,
       COUNT(t.Trip_ID) AS Scheduled_Trips,
       MIN(t.Departure_Time) AS First_Departure,
       MAX(t.Arrival_Time) AS Last_Arrival
FROM Driver d
JOIN Bus_Operator bo ON bo.Operator_ID = d.Operator_ID
LEFT JOIN Trip t ON t.Driver_ID = d.Driver_ID
                AND t.Trip_Status = 'Scheduled'
GROUP BY d.Driver_ID, d.Driver_Name, d.Driver_Status, bo.Operator_Name
ORDER BY Scheduled_Trips DESC, d.Driver_ID;


-- ============================================================================
-- Q11. Trips with occupancy at or above the average occupancy of all trips
--      (CTE + subquery; replace the WHERE condition with > 50 to find trips
--       that are more than half full)
-- ============================================================================
WITH trip_occupancy AS (
    SELECT t.Trip_ID,
           r.Source,
           r.Destination,
           b.Capacity,
           COUNT(tk.Ticket_ID) AS Active_Tickets,
           100.0 * COUNT(tk.Ticket_ID) / b.Capacity AS Occupancy_Pct
    FROM Trip t
    JOIN Route r ON r.Route_ID = t.Route_ID
    JOIN Bus b ON b.Bus_ID = t.Bus_ID
    LEFT JOIN Ticket tk ON tk.Trip_ID = t.Trip_ID
                       AND tk.Ticket_Status = 'Active'
    GROUP BY t.Trip_ID, r.Source, r.Destination, b.Capacity
)
SELECT Trip_ID,
       Source,
       Destination,
       Capacity,
       Active_Tickets,
       ROUND(Occupancy_Pct, 2) AS Occupancy_Pct
FROM trip_occupancy
WHERE Occupancy_Pct >= (SELECT AVG(Occupancy_Pct) FROM trip_occupancy)
ORDER BY Occupancy_Pct DESC, Trip_ID;


-- ============================================================================
-- Q12. Daily revenue with running total and percentage share of total revenue
--      (CTE + window functions)
-- ============================================================================
WITH daily AS (
    SELECT DATE(p.Payment_Date) AS Pay_Date,
           COUNT(*) AS Payments,
           SUM(p.Amount) AS Revenue
    FROM Payment p
    WHERE p.Payment_Status = 'Success'
    GROUP BY DATE(p.Payment_Date)
)
SELECT Pay_Date,
       Payments,
       Revenue,
       SUM(Revenue) OVER (ORDER BY Pay_Date) AS Running_Total,
       ROUND(Revenue * 100.0 / SUM(Revenue) OVER (), 2) AS Share_Pct
FROM daily
ORDER BY Pay_Date;
