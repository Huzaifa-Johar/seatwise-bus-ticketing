USE seatwise;

CREATE TABLE `User` (
  User_ID       INT           NOT NULL AUTO_INCREMENT,
  Name          VARCHAR(100)  NOT NULL,
  Email         VARCHAR(100)  NOT NULL,
  Phone         VARCHAR(15)   NULL,
  Password_Hash VARCHAR(255)  NOT NULL,
  Role          ENUM('Passenger', 'Admin') NOT NULL DEFAULT 'Passenger',
  PRIMARY KEY (User_ID),
  CONSTRAINT uq_user_email UNIQUE (Email)
) ENGINE = InnoDB;
