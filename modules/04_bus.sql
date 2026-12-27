USE seatwise;

CREATE TABLE Bus (
  Bus_ID          INT          NOT NULL AUTO_INCREMENT,
  Operator_ID     INT          NOT NULL,
  Registration_No VARCHAR(20)  NOT NULL,
  Bus_Type        VARCHAR(30)  NULL,
  Capacity        INT          NOT NULL,
  Bus_Status      ENUM('Active', 'Maintenance') NOT NULL DEFAULT 'Active',
  PRIMARY KEY (Bus_ID),
  CONSTRAINT uq_bus_registration UNIQUE (Registration_No),
  CONSTRAINT chk_bus_capacity CHECK (Capacity > 0),
  CONSTRAINT fk_bus_operator
    FOREIGN KEY (Operator_ID) REFERENCES Bus_Operator (Operator_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;
