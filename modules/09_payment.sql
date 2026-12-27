USE seatwise;

CREATE TABLE Payment (
  Payment_ID            INT           NOT NULL AUTO_INCREMENT,
  Booking_ID            INT           NOT NULL,
  Amount                DECIMAL(10,2) NOT NULL,
  Payment_Method        VARCHAR(30)   NOT NULL,
  Transaction_Reference VARCHAR(50)   NOT NULL,
  Payment_Date          DATETIME      NOT NULL,
  Payment_Status        ENUM('Success', 'Failed', 'Refunded') NOT NULL,
  PRIMARY KEY (Payment_ID),
  CONSTRAINT uq_payment_reference UNIQUE (Transaction_Reference),
  CONSTRAINT chk_payment_amount CHECK (Amount > 0),
  CONSTRAINT fk_payment_booking
    FOREIGN KEY (Booking_ID) REFERENCES Booking (Booking_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;
