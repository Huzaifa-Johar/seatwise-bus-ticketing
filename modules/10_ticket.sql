USE seatwise;

CREATE TABLE Ticket (
  Ticket_ID      INT           NOT NULL AUTO_INCREMENT,
  Booking_ID     INT           NOT NULL,
  Trip_ID        INT           NOT NULL,
  Seat_ID        INT           NOT NULL,
  Passenger_Name VARCHAR(100)  NOT NULL,
  Ticket_Price   DECIMAL(10,2) NOT NULL,
  Ticket_Status  ENUM('Active', 'Cancelled') NOT NULL DEFAULT 'Active',
  Active_Seat_ID INT GENERATED ALWAYS AS
    (IF(Ticket_Status = 'Active', Seat_ID, NULL)) VIRTUAL,
  PRIMARY KEY (Ticket_ID),
  CONSTRAINT uq_ticket_trip_seat UNIQUE (Trip_ID, Active_Seat_ID),
  CONSTRAINT chk_ticket_price CHECK (Ticket_Price >= 0),
  CONSTRAINT fk_ticket_booking
    FOREIGN KEY (Booking_ID) REFERENCES Booking (Booking_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ticket_trip
    FOREIGN KEY (Trip_ID) REFERENCES Trip (Trip_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ticket_seat
    FOREIGN KEY (Seat_ID) REFERENCES Seat (Seat_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE
);
