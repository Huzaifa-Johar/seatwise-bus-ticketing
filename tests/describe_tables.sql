USE seatwise;

SELECT
  TABLE_NAME,
  ORDINAL_POSITION,
  COLUMN_NAME,
  COLUMN_TYPE,
  IS_NULLABLE,
  COLUMN_KEY,
  COLUMN_DEFAULT,
  EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'seatwise'
ORDER BY FIELD(LOWER(TABLE_NAME),
  'user', 'bus_operator', 'driver', 'bus', 'route', 'seat',
  'trip', 'booking', 'payment', 'ticket', 'cancellation'),
  ORDINAL_POSITION;

SELECT
  TABLE_NAME,
  CONSTRAINT_NAME,
  CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'seatwise'
ORDER BY FIELD(LOWER(TABLE_NAME),
  'user', 'bus_operator', 'driver', 'bus', 'route', 'seat',
  'trip', 'booking', 'payment', 'ticket', 'cancellation'),
  CONSTRAINT_TYPE,
  CONSTRAINT_NAME;
