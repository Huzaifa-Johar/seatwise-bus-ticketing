USE seatwise;

CREATE TABLE Driver (
  Driver_ID      INT          NOT NULL AUTO_INCREMENT,
  Operator_ID    INT          NOT NULL,
  Driver_Name    VARCHAR(100) NOT NULL,
  Phone          VARCHAR(15)  NULL,
  License_Number VARCHAR(30)  NOT NULL,
  License_Expiry DATE         NOT NULL,
  Driver_Status  ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
  PRIMARY KEY (Driver_ID),
  CONSTRAINT uq_driver_license UNIQUE (License_Number),
  CONSTRAINT fk_driver_operator
    FOREIGN KEY (Operator_ID) REFERENCES Bus_Operator (Operator_ID)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;
