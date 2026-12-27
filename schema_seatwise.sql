DROP DATABASE IF EXISTS seatwise;
CREATE DATABASE seatwise
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE seatwise;

CREATE TABLE `User` (
    User_ID INT NOT NULL AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Phone VARCHAR(15),
    Password_Hash VARCHAR(255) NOT NULL,
    Role ENUM('Passenger', 'Admin') NOT NULL DEFAULT 'Passenger',
    PRIMARY KEY (User_ID),
    UNIQUE (Email)
);

CREATE TABLE Bus_Operator (
    Operator_ID INT NOT NULL AUTO_INCREMENT,
    Operator_Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Phone VARCHAR(15),
    Address VARCHAR(255),
    PRIMARY KEY (Operator_ID),
    UNIQUE (Email)
);

CREATE TABLE Driver (
    Driver_ID INT NOT NULL AUTO_INCREMENT,
    Operator_ID INT NOT NULL,
    Driver_Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(15),
    License_Number VARCHAR(30) NOT NULL,
    License_Expiry DATE NOT NULL,
    Driver_Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
    PRIMARY KEY (Driver_ID),
    UNIQUE (License_Number),
    FOREIGN KEY (Operator_ID) REFERENCES Bus_Operator (Operator_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Bus (
    Bus_ID INT NOT NULL AUTO_INCREMENT,
    Operator_ID INT NOT NULL,
    Registration_No VARCHAR(20) NOT NULL,
    Bus_Type VARCHAR(30),
    Capacity INT NOT NULL,
    Bus_Status ENUM('Active', 'Maintenance') NOT NULL DEFAULT 'Active',
    PRIMARY KEY (Bus_ID),
    UNIQUE (Registration_No),
    CHECK (Capacity > 0),
    FOREIGN KEY (Operator_ID) REFERENCES Bus_Operator (Operator_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Route (
    Route_ID INT NOT NULL AUTO_INCREMENT,
    Source VARCHAR(50) NOT NULL,
    Destination VARCHAR(50) NOT NULL,
    Distance_KM DECIMAL(6,1) NOT NULL,
    PRIMARY KEY (Route_ID),
    UNIQUE (Source, Destination),
    CHECK (Distance_KM > 0),
    CHECK (Source <> Destination)
);

CREATE TABLE Seat (
    Seat_ID INT NOT NULL AUTO_INCREMENT,
    Bus_ID INT NOT NULL,
    Seat_Number VARCHAR(5) NOT NULL,
    Seat_Type VARCHAR(20),
    PRIMARY KEY (Seat_ID),
    UNIQUE (Bus_ID, Seat_Number),
    FOREIGN KEY (Bus_ID) REFERENCES Bus (Bus_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Trip (
    Trip_ID INT NOT NULL AUTO_INCREMENT,
    Bus_ID INT NOT NULL,
    Route_ID INT NOT NULL,
    Driver_ID INT NOT NULL,
    Departure_Time DATETIME NOT NULL,
    Arrival_Time DATETIME NOT NULL,
    Fare DECIMAL(10,2) NOT NULL,
    Trip_Status ENUM('Scheduled', 'Departed', 'Cancelled') NOT NULL DEFAULT 'Scheduled',
    PRIMARY KEY (Trip_ID),
    CHECK (Arrival_Time > Departure_Time),
    CHECK (Fare >= 0),
    FOREIGN KEY (Bus_ID) REFERENCES Bus (Bus_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Route_ID) REFERENCES Route (Route_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Driver_ID) REFERENCES Driver (Driver_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Booking (
    Booking_ID INT NOT NULL AUTO_INCREMENT,
    User_ID INT NOT NULL,
    Booking_Date DATETIME NOT NULL,
    Total_Amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Booking_Status ENUM('Pending', 'Confirmed', 'Cancelled') NOT NULL DEFAULT 'Pending',
    PRIMARY KEY (Booking_ID),
    CHECK (Total_Amount >= 0),
    FOREIGN KEY (User_ID) REFERENCES `User` (User_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Payment (
    Payment_ID INT NOT NULL AUTO_INCREMENT,
    Booking_ID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Method VARCHAR(30) NOT NULL,
    Transaction_Reference VARCHAR(50) NOT NULL,
    Payment_Date DATETIME NOT NULL,
    Payment_Status ENUM('Success', 'Failed', 'Refunded') NOT NULL,
    PRIMARY KEY (Payment_ID),
    UNIQUE (Transaction_Reference),
    CHECK (Amount > 0),
    FOREIGN KEY (Booking_ID) REFERENCES Booking (Booking_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Ticket (
    Ticket_ID INT NOT NULL AUTO_INCREMENT,
    Booking_ID INT NOT NULL,
    Trip_ID INT NOT NULL,
    Seat_ID INT NOT NULL,
    Passenger_Name VARCHAR(100) NOT NULL,
    Ticket_Price DECIMAL(10,2) NOT NULL,
    Ticket_Status ENUM('Active', 'Cancelled') NOT NULL DEFAULT 'Active',
    PRIMARY KEY (Ticket_ID),
    Active_Seat_ID INT GENERATED ALWAYS AS
        (IF(Ticket_Status = 'Active', Seat_ID, NULL)) VIRTUAL,
    UNIQUE (Trip_ID, Active_Seat_ID),
    CHECK (Ticket_Price >= 0),
    FOREIGN KEY (Booking_ID) REFERENCES Booking (Booking_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Trip_ID) REFERENCES Trip (Trip_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Seat_ID) REFERENCES Seat (Seat_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Cancellation (
    Cancellation_ID INT NOT NULL AUTO_INCREMENT,
    Ticket_ID INT NOT NULL,
    Cancellation_Date DATETIME NOT NULL,
    Reason VARCHAR(255),
    Refund_Amount DECIMAL(10,2) NOT NULL,
    Refund_Status ENUM('Pending', 'Paid') NOT NULL DEFAULT 'Pending',
    PRIMARY KEY (Cancellation_ID),
    UNIQUE (Ticket_ID),
    CHECK (Refund_Amount >= 0),
    FOREIGN KEY (Ticket_ID) REFERENCES Ticket (Ticket_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);