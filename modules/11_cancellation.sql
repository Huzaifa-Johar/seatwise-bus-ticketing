USE seatwise;

CREATE TABLE Cancellation (
  Cancellation_ID   INT           NOT NULL AUTO_INCREMENT,
  Ticket_ID         INT           NOT NULL,
  Cancellation_Date DATETIME      NOT NULL,
  Reason            VARCHAR(255)  NULL,
  Refund_Amount     DECIMAL(10,2) NOT NULL,
  Refund_Status     ENUM('Pending', 'Paid') NOT NULL DEFAULT 'Pending',
  PRIMARY KEY (Cancellation_ID),
  CONSTRAINT uq_cancellation_ticket UNIQUE (Ticket_ID),
  CONSTRAINT chk_cancellation_refund CHECK (Refund_Amount >= 0),
  CONSTRAINT fk_cancellation_ticket
    FOREIGN KEY (Ticket_ID) REFERENCES Ticket (Ticket_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;
