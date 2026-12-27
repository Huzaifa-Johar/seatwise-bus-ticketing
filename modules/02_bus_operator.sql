USE seatwise;

CREATE TABLE Bus_Operator (
  Operator_ID   INT           NOT NULL AUTO_INCREMENT,
  Operator_Name VARCHAR(100)  NOT NULL,
  Email         VARCHAR(100)  NOT NULL,
  Phone         VARCHAR(15)   NULL,
  Address       VARCHAR(255)  NULL,
  PRIMARY KEY (Operator_ID),
  CONSTRAINT uq_operator_email UNIQUE (Email)
) ENGINE = InnoDB;
