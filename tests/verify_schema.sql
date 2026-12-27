USE seatwise;

SHOW TABLES;

SELECT COUNT(*) AS table_count
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'seatwise'
  AND TABLE_TYPE = 'BASE TABLE';

SELECT
  CASE
    WHEN COUNT(*) = 11 THEN 'PASS: exactly 11 base tables found'
    ELSE CONCAT('FAIL: expected 11 base tables, found ', COUNT(*))
  END AS schema_check
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'seatwise'
  AND TABLE_TYPE = 'BASE TABLE';

SELECT
  expected.table_name,
  CASE WHEN t.TABLE_NAME IS NULL THEN 'MISSING' ELSE 'OK' END AS status
FROM (
  SELECT 'user' AS table_name
  UNION ALL SELECT 'bus_operator'
  UNION ALL SELECT 'driver'
  UNION ALL SELECT 'bus'
  UNION ALL SELECT 'route'
  UNION ALL SELECT 'seat'
  UNION ALL SELECT 'trip'
  UNION ALL SELECT 'booking'
  UNION ALL SELECT 'payment'
  UNION ALL SELECT 'ticket'
  UNION ALL SELECT 'cancellation'
) AS expected
LEFT JOIN information_schema.TABLES AS t
  ON t.TABLE_SCHEMA = 'seatwise'
 AND t.TABLE_TYPE = 'BASE TABLE'
 AND LOWER(t.TABLE_NAME) = expected.table_name
ORDER BY FIELD(expected.table_name,
  'user', 'bus_operator', 'driver', 'bus', 'route', 'seat',
  'trip', 'booking', 'payment', 'ticket', 'cancellation');
