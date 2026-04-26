-- ============================================================
--  flight_db  –  Full schema + seed data
-- ============================================================

DROP DATABASE IF EXISTS flight_db;
CREATE DATABASE flight_db;
USE flight_db;

-- ── 1. Airline ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Airline (
    AirlineID        INT AUTO_INCREMENT PRIMARY KEY,
    AirlineName      VARCHAR(100) NOT NULL,
    ContactNumber    VARCHAR(20),
    OperatingRegion  VARCHAR(100)
);

-- ── 2. Airport ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Airport (
    AirportCode  CHAR(3)      PRIMARY KEY,
    AirportName  VARCHAR(150) NOT NULL,
    Location     VARCHAR(100),
    Facilities   VARCHAR(255)
);

-- ── 3. Flight ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Flight (
    FlightID               INT AUTO_INCREMENT PRIMARY KEY,
    FlightNumber           VARCHAR(10)  NOT NULL,
    DepartureDateTime      DATETIME     NOT NULL,
    ArrivalDateTime        DATETIME     NOT NULL,
    OriginAirportCode      CHAR(3)      NOT NULL,
    DestinationAirportCode CHAR(3)      NOT NULL,
    AvailableSeats         INT          NOT NULL DEFAULT 0,
    AirlineID              INT          NOT NULL,
    FOREIGN KEY (OriginAirportCode)      REFERENCES Airport(AirportCode),
    FOREIGN KEY (DestinationAirportCode) REFERENCES Airport(AirportCode),
    FOREIGN KEY (AirlineID)              REFERENCES Airline(AirlineID)
);

-- ── 4. Passenger ────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Passenger (
    PassengerID    INT AUTO_INCREMENT PRIMARY KEY,
    FirstName      VARCHAR(50)  NOT NULL,
    LastName       VARCHAR(50)  NOT NULL,
    Email          VARCHAR(100) NOT NULL,
    PassportNumber VARCHAR(20)  NOT NULL
);

-- ── 5. Booking ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Booking (
    BookingID     INT AUTO_INCREMENT PRIMARY KEY,
    FlightID      INT         NOT NULL,
    PassengerID   INT         NOT NULL,
    PaymentStatus VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (FlightID)    REFERENCES Flight(FlightID),
    FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID)
);

-- ── 6. Payment ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Payment (
    PaymentID           INT AUTO_INCREMENT PRIMARY KEY,
    BookingID           INT            NOT NULL,
    PaymentMethod       VARCHAR(50)    NOT NULL,
    Amount              DECIMAL(10,2)  NOT NULL,
    TransactionDateTime DATETIME       NOT NULL,
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
);

-- ============================================================
--  SEED DATA
-- ============================================================

INSERT INTO Airline (AirlineName, ContactNumber, OperatingRegion) VALUES
('IndiGo',          '1800-180-3838', 'South Asia'),
('Air India',       '1860-233-1407', 'Global'),
('SpiceJet',        '1800-180-3333', 'South Asia'),
('Vistara',         '1860-108-9999', 'India & SE Asia'),
('Emirates',        '+971-4-214-4444','Middle East & Global');

INSERT INTO Airport (AirportCode, AirportName, Location, Facilities) VALUES
('MAA', 'Chennai International Airport',  'Chennai, Tamil Nadu',   'WiFi, Lounges, Duty-Free, Metro Link'),
('BOM', 'Chhatrapati Shivaji Maharaj International','Mumbai, Maharashtra','WiFi, Lounges, Duty-Free, Sky Bridge'),
('DEL', 'Indira Gandhi International Airport','New Delhi',          'WiFi, Lounges, Duty-Free, Metro Link'),
('BLR', 'Kempegowda International Airport','Bangalore, Karnataka', 'WiFi, Lounges, Retail, Bus Shuttle'),
('DXB', 'Dubai International Airport',    'Dubai, UAE',            'WiFi, Luxury Lounges, Duty-Free, Metro');

INSERT INTO Flight (FlightNumber, DepartureDateTime, ArrivalDateTime, OriginAirportCode, DestinationAirportCode, AvailableSeats, AirlineID) VALUES
('6E-201',  '2025-08-01 06:00:00', '2025-08-01 08:15:00', 'MAA', 'BOM', 120, 1),
('AI-302',  '2025-08-02 09:30:00', '2025-08-02 11:45:00', 'DEL', 'MAA', 85,  2),
('SG-415',  '2025-08-03 13:00:00', '2025-08-03 15:20:00', 'BOM', 'BLR', 60,  3),
('UK-527',  '2025-08-04 17:45:00', '2025-08-04 19:50:00', 'BLR', 'DEL', 95,  4),
('EK-541',  '2025-08-05 22:00:00', '2025-08-06 00:30:00', 'MAA', 'DXB', 200, 5);

INSERT INTO Passenger (FirstName, LastName, Email, PassportNumber) VALUES
('Arjun',   'Sharma',   'arjun.sharma@email.com',   'P1234567'),
('Priya',   'Nair',     'priya.nair@email.com',     'P2345678'),
('Rohit',   'Verma',    'rohit.verma@email.com',    'P3456789'),
('Meena',   'Iyer',     'meena.iyer@email.com',     'P4567890'),
('Samuel',  'Raj',      'samuel.raj@email.com',     'P5678901');

INSERT INTO Booking (FlightID, PassengerID, PaymentStatus) VALUES
(1, 1, 'Paid'),
(2, 2, 'Paid'),
(3, 3, 'Paid'),
(4, 4, 'Paid'),
(5, 5, 'Paid');

INSERT INTO Payment (BookingID, PaymentMethod, Amount, TransactionDateTime) VALUES
(1, 'Credit Card', 4500.00,  '2025-07-15 10:23:00'),
(2, 'UPI',         3200.00,  '2025-07-16 14:05:00'),
(3, 'Debit Card',  2800.00,  '2025-07-17 09:45:00'),
(4, 'Net Banking', 5100.00,  '2025-07-18 11:30:00'),
(5, 'Credit Card', 18500.00, '2025-07-19 16:55:00');
