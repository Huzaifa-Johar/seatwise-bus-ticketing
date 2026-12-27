# SeatWise: Bus Ticketing System

CS-220 Database Systems (BESE-16B), Faculty of Computing

**Team:** Muhammad Huzaifa Johar, Muhammad Talal Tahir, Muhammad Faizan Asif, Muhammad Rayyan Bilal

**Instructor:** Mehwish Kiran

## Overview

A MySQL database for bus ticketing: trip search, seat booking, payment records, cancellation with refunds, and administrative data. It prevents double booking and supports consistent handling of buses, drivers, routes, bookings, payments and cancellations.

## Requirements

- MySQL Server 8.0.16 or later (`CHECK` constraints are enforced from 8.0.16)
- MySQL Workbench

## Files

| File | Contents |
| --- | --- |
| `schema_seatwise.sql` | Database `seatwise`, 11 tables and all constraints (combined script) |
| `seed_seatwise.sql` | Sample data: at least 10 meaningful rows per table |
| `modules/` | The same schema split into numbered files (`00_database.sql` to `11_cancellation.sql`) for review |
| `tests/verify_schema.sql` | Verifies that exactly 11 base tables exist |
| `tests/describe_tables.sql` | Lists all columns and constraints for every table |

## Setup

Run these files once each, in this order, from MySQL Workbench (File > Open SQL Script, then execute the whole script with Ctrl+Shift+Enter):

1. `schema_seatwise.sql`
2. `seed_seatwise.sql`

`schema_seatwise.sql` drops and recreates the `seatwise` database, so running it again resets all data. To reload from scratch, run `schema_seatwise.sql` and then `seed_seatwise.sql`.

To review or run the schema module by module, execute the files in `modules/` in numeric order instead (`00_database.sql`, then `01_user.sql` through `11_cancellation.sql`).

## Verification

After loading the schema, run `tests/verify_schema.sql`: it should report `table_count = 11`, `PASS: exactly 11 base tables found`, and `OK` for all 11 table names. Run `tests/describe_tables.sql` to see every column and constraint.

## Phase 3: triggers, procedures and transactions

After the schema and seed data, run these:

| File | Contents |
| --- | --- |
| `sql/05_triggers.sql` | 4 triggers: trip overlap, ticket checks, payment before confirmation |
| `sql/06_functions_procedures.sql` | Refund function; booking and cancellation procedures |
| `sql/07_transactions.sql` | COMMIT/ROLLBACK, SAVEPOINT and locking examples (run statement by statement) |
| `tests/test_phase3.sql` | Tests for triggers and procedures (run with `mysql --force`, then reload the data) |

Refund policy: 100% if cancelled 24 hours or more before departure, 50% if later, nothing after departure.
A trip cancelled by the operator is refunded in full.

Views, complex queries and indexes are to be added next.
