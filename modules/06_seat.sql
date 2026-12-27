USE seatwise;

CREATE TABLE Seat (
  Seat_ID     INT          NOT NULL AUTO_INCREMENT,
  Bus_ID      INT          NOT NULL,
  Seat_Number VARCHAR(5)   NOT NULL,
  Seat_Type   VARCHAR(20)  NULL,
  PRIMARY KEY (Seat_ID),
  CONSTRAINT uq_seat_bus_number UNIQUE (Bus_ID, Seat_Number),
  CONSTRAINT fk_seat_bus
    FOREIGN KEY (Bus_ID) REFERENCES Bus (Bus_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;
