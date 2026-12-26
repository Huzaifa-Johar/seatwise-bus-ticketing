# SeatWise: Bus Ticketing System

CS-220 Database Systems (BESE-16B), Faculty of Computing

**Team:** Muhammad Huzaifa Johar, Muhammad Talal Tahir, Muhammad Faizan Asif, Muhammad Rayyan Bilal

## Overview
A MySQL database for bus ticketing: trip search, seat booking, payment records, cancellation with refunds, and admin reports. It prevents double booking and overlapping bus or driver schedules.

## Requirements
- MySQL Server 8.0.16 or later
- MySQL Workbench

## Files
| File | Contents |
| --- | --- |
| `schema_phase2.sql` | Database, 11 tables, constraints, 4 triggers |
| `seed_phase2.sql` | Sample data |
| `phase3.sql` | Views, function, procedures, queries, indexes, transactions |

## Setup
Run each whole file once, in this order:

1. `schema_phase2.sql`
2. `seed_phase2.sql`
3. `phase3.sql`

To start again, run `DROP DATABASE seatwise;` first. This deletes all its data.

## Usage
```sql
USE seatwise;
SELECT * FROM vw_trip_details WHERE Destination = 'Lahore';
CALL sp_book_seat(1, 1, 4, 'Passenger Name', 'Card', 'TXN-NEW-1');
SET @ticket = (SELECT Ticket_ID FROM Ticket WHERE Trip_ID = 1 AND Active_Seat_ID = 4);
CALL sp_cancel_ticket(@ticket, 'Change of plans');
```
Booking and cancellation work only for trips that have not departed. The sample trips run from 10 to 19 January 2027.

## Limitations
- No web or mobile interface; the system is used through SQL.
- No payment gateway; payments are recorded as successful.
- Login and password hashing are not implemented.