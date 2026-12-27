USE seatwise;

CREATE TABLE Booking (
  Booking_ID     INT           NOT NULL AUTO_INCREMENT,
  User_ID        INT           NOT NULL,
  Booking_Date   DATETIME      NOT NULL,
  Total_Amount   DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  Booking_Status ENUM('Pending', 'Confirmed', 'Cancelled') NOT NULL DEFAULT 'Pending',
  PRIMARY KEY (Booking_ID),
  CONSTRAINT chk_booking_total CHECK (Total_Amount >= 0),
  CONSTRAINT fk_booking_user
    FOREIGN KEY (User_ID) REFERENCES `User` (User_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;
