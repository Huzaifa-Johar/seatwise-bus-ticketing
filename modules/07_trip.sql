USE seatwise;

CREATE TABLE Trip (
  Trip_ID        INT           NOT NULL AUTO_INCREMENT,
  Bus_ID         INT           NOT NULL,
  Route_ID       INT           NOT NULL,
  Driver_ID      INT           NOT NULL,
  Departure_Time DATETIME      NOT NULL,
  Arrival_Time   DATETIME      NOT NULL,
  Fare           DECIMAL(10,2) NOT NULL,
  Trip_Status    ENUM('Scheduled', 'Departed', 'Cancelled') NOT NULL DEFAULT 'Scheduled',
  PRIMARY KEY (Trip_ID),
  CONSTRAINT chk_trip_times CHECK (Arrival_Time > Departure_Time),
  CONSTRAINT chk_trip_fare CHECK (Fare >= 0),
  CONSTRAINT fk_trip_bus
    FOREIGN KEY (Bus_ID) REFERENCES Bus (Bus_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_trip_route
    FOREIGN KEY (Route_ID) REFERENCES Route (Route_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_trip_driver
    FOREIGN KEY (Driver_ID) REFERENCES Driver (Driver_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;
