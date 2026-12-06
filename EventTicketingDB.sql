USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'EventTicketingDB')
BEGIN
    ALTER DATABASE EventTicketingDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE EventTicketingDB;
END
GO

CREATE DATABASE EventTicketingDB;
GO

USE EventTicketingDB;
GO

-- 1. Venues Table
CREATE TABLE Venues (
    venue_id INT PRIMARY KEY IDENTITY(1,1),
    venue_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    address VARCHAR(255),
    max_capacity INT NOT NULL CHECK (max_capacity > 0)
);
GO

-- 2. Events Table
CREATE TABLE Events (
    event_id INT PRIMARY KEY IDENTITY(1,1),
    venue_id INT NOT NULL,
    event_name VARCHAR(150) NOT NULL,
    category VARCHAR(50),
    event_date DATE NOT NULL,
    start_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'Upcoming' CHECK (status IN ('Upcoming', 'Ongoing', 'Completed', 'Cancelled')),
    CONSTRAINT FK_Events_Venues FOREIGN KEY (venue_id) REFERENCES Venues(venue_id) ON DELETE NO ACTION
);
GO

-- 3. Attendees Table
CREATE TABLE Attendees (
    attendee_id INT PRIMARY KEY IDENTITY(1,1),
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    city VARCHAR(50),
    created_at DATETIME DEFAULT GETDATE()
);
GO

-- 4. Tickets Table
CREATE TABLE Tickets (
    ticket_id INT PRIMARY KEY IDENTITY(1,1),
    event_id INT NOT NULL,
    ticket_type VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    total_quantity INT NOT NULL CHECK (total_quantity > 0),
    CONSTRAINT FK_Tickets_Events FOREIGN KEY (event_id) REFERENCES Events(event_id) ON DELETE CASCADE
);
GO

-- 5. Registrations Table
CREATE TABLE Registrations (
    registration_id INT PRIMARY KEY IDENTITY(1,1),
    attendee_id INT NOT NULL,
    ticket_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    registration_date DATETIME DEFAULT GETDATE(),
    booking_status VARCHAR(20) DEFAULT 'Confirmed' CHECK (booking_status IN ('Confirmed', 'Pending', 'Cancelled')),
    CONSTRAINT FK_Registrations_Attendees FOREIGN KEY (attendee_id) REFERENCES Attendees(attendee_id) ON DELETE CASCADE,
    CONSTRAINT FK_Registrations_Tickets FOREIGN KEY (ticket_id) REFERENCES Tickets(ticket_id) ON DELETE CASCADE
);
GO

-- 6. Payments Table
CREATE TABLE Payments (
    payment_id INT PRIMARY KEY IDENTITY(1,1),
    registration_id INT UNIQUE NOT NULL,
    amount_paid DECIMAL(10, 2) NOT NULL CHECK (amount_paid >= 0),
    payment_method VARCHAR(30) NOT NULL CHECK (payment_method IN ('Credit Card', 'Debit Card', 'JazzCash', 'EasyPaisa', 'Bank Transfer')),
    payment_status VARCHAR(20) DEFAULT 'Paid' CHECK (payment_status IN ('Paid', 'Pending', 'Refunded')),
    payment_date DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Payments_Registrations FOREIGN KEY (registration_id) REFERENCES Registrations(registration_id) ON DELETE CASCADE
);
GO

INSERT INTO Venues (venue_name, city, address, max_capacity) VALUES
('Expo Center Hall 1', 'Karachi', 'University Road, Gulshan-e-Iqbal', 1500),
('Alhamra Arts Council', 'Lahore', 'Mall Road, Lahore', 800),
('Jinnah Convention Center', 'Islamabad', 'Constitution Avenue, G-5', 2000),
('Nishtar Hall', 'Peshawar', 'GT Road, Peshawar', 600),
('Arts Council Auditorium', 'Karachi', 'M.R. Kiyani Road, Saddar', 500);

INSERT INTO Events (venue_id, event_name, category, event_date, start_time, status) VALUES
(1, 'Pakistan Tech & AI Summit 2026', 'Technology', '2026-12-10', '10:00:00', 'Upcoming'),
(2, 'Sufi Night & Qawwali Festival', 'Music', '2026-12-15', '20:00:00', 'Upcoming'),
(3, 'National Startup Pitch Expo', 'Business', '2026-11-10', '09:30:00', 'Completed'),
(1, 'Karachi Food & Culture Gala', 'Festival', '2026-12-22', '16:00:00', 'Upcoming'),
(5, 'Data Science Bootcamp Live', 'Workshop', '2026-11-18', '11:00:00', 'Completed'),
(4, 'Youth Leadership Conference', 'Seminar', '2026-12-28', '10:00:00', 'Cancelled');

INSERT INTO Attendees (full_name, email, phone, city) VALUES
('Zulqarnain Ahmed', 'zulqarnain@example.com', '0300-1112233', 'Karachi'),
('Hyder Ali', 'hyder.ali@example.com', '0301-2223344', 'Karachi'),
('Khetrai Kumar', 'khetrai@example.com', '0302-3334455', 'Hyderabad'),
('Abdul Ahad', 'abdul.ahad@example.com', '0303-4445566', 'Lahore'),
('Abbas Raza', 'abbas.raza@example.com', '0304-5556677', 'Islamabad'),
('Sara Khan', 'sara.khan@example.com', '0305-6667788', 'Lahore'),
('Usman Tariq', 'usman.t@example.com', '0306-7778899', 'Karachi'),
('Ayesha Malik', 'ayesha.m@example.com', '0307-8889900', 'Islamabad');

INSERT INTO Tickets (event_id, ticket_type, price, total_quantity) VALUES
(1, 'VIP Pass', 5000.00, 100),
(1, 'General Admission', 1500.00, 500),
(1, 'Student Pass', 800.00, 200),
(2, 'Front Row VIP', 4000.00, 150),
(2, 'Standard', 1200.00, 400),
(3, 'Investor VIP', 6000.00, 100),
(3, 'Founder General', 2000.00, 300),
(4, 'Family Pass', 2500.00, 300),
(5, 'Workshop Seat', 1000.00, 150);

INSERT INTO Registrations (attendee_id, ticket_id, quantity, booking_status) VALUES
(1, 1, 2, 'Confirmed'),
(2, 3, 1, 'Confirmed'),
(3, 2, 3, 'Confirmed'),
(4, 4, 2, 'Confirmed'),
(5, 6, 1, 'Confirmed'),
(6, 5, 4, 'Confirmed'),
(7, 8, 2, 'Pending'),
(8, 9, 1, 'Confirmed'),
(1, 4, 1, 'Confirmed'),
(2, 8, 3, 'Cancelled');

INSERT INTO Payments (registration_id, amount_paid, payment_method, payment_status) VALUES
(1, 10000.00, 'Credit Card', 'Paid'),
(2, 800.00, 'JazzCash', 'Paid'),
(3, 4500.00, 'EasyPaisa', 'Paid'),
(4, 8000.00, 'Bank Transfer', 'Paid'),
(5, 6000.00, 'Credit Card', 'Paid'),
(6, 4800.00, 'Debit Card', 'Paid'),
(7, 5000.00, 'JazzCash', 'Pending'),
(8, 1000.00, 'EasyPaisa', 'Paid'),
(9, 4000.00, 'Credit Card', 'Paid'),
(10, 7500.00, 'Debit Card', 'Refunded');
GO

-- A. VIEW: Event Sales Summary
CREATE VIEW vw_EventSalesSummary AS
SELECT 
    e.event_id,
    e.event_name,
    e.event_date,
    v.venue_name,
    v.city,
    ISNULL(SUM(r.quantity), 0) AS total_tickets_sold,
    ISNULL(SUM(p.amount_paid), 0) AS total_revenue
FROM Events e
JOIN Venues v ON e.venue_id = v.venue_id
LEFT JOIN Tickets t ON e.event_id = t.event_id
LEFT JOIN Registrations r ON t.ticket_id = r.ticket_id AND r.booking_status = 'Confirmed'
LEFT JOIN Payments p ON r.registration_id = p.registration_id AND p.payment_status = 'Paid'
GROUP BY e.event_id, e.event_name, e.event_date, v.venue_name, v.city;
GO

-- B. STORED PROCEDURE: Automated Ticket Booking with Stock Validation
CREATE PROCEDURE sp_BookTicket
    @p_attendee_id INT,
    @p_ticket_id INT,
    @p_quantity INT,
    @p_payment_method VARCHAR(30)
AS
BEGIN
    DECLARE @total_qty INT;
    DECLARE @sold_qty INT;
    DECLARE @ticket_price DECIMAL(10,2);
    DECLARE @total_bill DECIMAL(10,2);
    DECLARE @new_reg_id INT;

    -- 1. Get total capacity and price of the ticket
    SELECT @total_qty = total_quantity, @ticket_price = price
    FROM Tickets 
    WHERE ticket_id = @p_ticket_id;

    -- 2. Calculate how many tickets are already confirmed
    SELECT @sold_qty = ISNULL(SUM(quantity), 0)
    FROM Registrations 
    WHERE ticket_id = @p_ticket_id AND booking_status = 'Confirmed';

    -- 3. Check if enough tickets remain
    IF (@total_qty - @sold_qty) < @p_quantity
    BEGIN
        PRINT 'Booking Failed: Not enough tickets available.';
        RETURN;
    END

    -- 4. Start transaction to insert both Registration and Payment safely
    BEGIN TRANSACTION;

    INSERT INTO Registrations (attendee_id, ticket_id, quantity, booking_status)
    VALUES (@p_attendee_id, @p_ticket_id, @p_quantity, 'Confirmed');

    SELECT @new_reg_id = MAX(registration_id) FROM Registrations;
    SET @total_bill = @ticket_price * @p_quantity;

    INSERT INTO Payments (registration_id, amount_paid, payment_method, payment_status)
    VALUES (@new_reg_id, @total_bill, @p_payment_method, 'Paid');

    IF @@ERROR <> 0
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT 'Error occurred. Transaction rolled back.';
    END
    ELSE
    BEGIN
        COMMIT TRANSACTION;
        SELECT 'Ticket Booked Successfully!' AS Status_Message, 
               @new_reg_id AS Registration_ID, 
               @total_bill AS Total_Paid;
    END
END;
GO

--- Testing All Tables & Advanced Objects---
SELECT * FROM Venues;
SELECT * FROM Events;
SELECT * FROM Attendees;
SELECT * FROM Tickets;
SELECT * FROM Registrations;
SELECT * FROM Payments;

-- View the Virtual Table (VIEW)
SELECT * FROM vw_EventSalesSummary;

-- Execute the Stored Procedure (Books 2 VIP tickets for Attendee ID 3 via JazzCash)
EXEC sp_BookTicket @p_attendee_id = 3, @p_ticket_id = 1, @p_quantity = 2, @p_payment_method = 'JazzCash';

-- Verify updated sales in the VIEW after Stored Procedure execution
SELECT * FROM vw_EventSalesSummary;
GO

-- CRUD OPERATIONS DEMONSTRATION (Create, Read, Update, Delete)

-- 1. CREATE (INSERT): Add a new attendee
INSERT INTO Attendees (full_name, email, phone, city)
VALUES ('Bilal Ahmed', 'bilal.ahmed@example.com', '0308-9990011', 'Karachi');

-- 2. READ (SELECT): Retrieve the newly added attendee
SELECT * FROM Attendees WHERE email = 'bilal.ahmed@example.com';

-- 3. UPDATE: Update the attendee's phone number and city
UPDATE Attendees
SET phone = '0311-5554433', city = 'Lahore'
WHERE email = 'bilal.ahmed@example.com';

-- 4. DELETE: Remove the test attendee record
DELETE FROM Attendees
WHERE email = 'bilal.ahmed@example.com';
GO


-- Reporting Queries--

-- Query 1: Upcoming events with venue details
SELECT e.event_id, e.event_name, e.category, e.event_date, e.start_time, v.venue_name, v.city
FROM Events e
JOIN Venues v ON e.venue_id = v.venue_id
WHERE e.status = 'Upcoming'
ORDER BY e.event_date ASC;

-- Query 2: Total revenue generated per event
SELECT e.event_name, SUM(p.amount_paid) AS total_revenue
FROM Events e
JOIN Tickets t ON e.event_id = t.event_id
JOIN Registrations r ON t.ticket_id = r.ticket_id
JOIN Payments p ON r.registration_id = p.registration_id
WHERE p.payment_status = 'Paid'
GROUP BY e.event_id, e.event_name
ORDER BY total_revenue DESC;

-- Query 3: Ticket inventory (Total, Sold, and Remaining tickets per tier)
SELECT 
    e.event_name, 
    t.ticket_type, 
    t.price, 
    t.total_quantity,
    ISNULL(SUM(r.quantity), 0) AS tickets_sold,
    t.total_quantity - ISNULL(SUM(r.quantity), 0) AS remaining_tickets
FROM Tickets t
JOIN Events e ON t.event_id = e.event_id
LEFT JOIN Registrations r ON t.ticket_id = r.ticket_id AND r.booking_status = 'Confirmed'
GROUP BY t.ticket_id, e.event_name, t.ticket_type, t.price, t.total_quantity;

-- Query 4: Complete attendee booking history with payment details
SELECT a.full_name, a.email, e.event_name, t.ticket_type, r.quantity, p.amount_paid, p.payment_method, p.payment_status
FROM Attendees a
JOIN Registrations r ON a.attendee_id = r.attendee_id
JOIN Tickets t ON r.ticket_id = t.ticket_id
JOIN Events e ON t.event_id = e.event_id
LEFT JOIN Payments p ON r.registration_id = p.registration_id
ORDER BY a.full_name;

-- Query 5: Revenue breakdown by payment method
SELECT payment_method, COUNT(payment_id) AS total_transactions, SUM(amount_paid) AS total_collected
FROM Payments
WHERE payment_status = 'Paid'
GROUP BY payment_method
ORDER BY total_collected DESC;

-- Query 6: Top spending attendees
SELECT a.full_name, a.city, COUNT(r.registration_id) AS total_bookings, SUM(p.amount_paid) AS total_spent
FROM Attendees a
JOIN Registrations r ON a.attendee_id = r.attendee_id
JOIN Payments p ON r.registration_id = p.registration_id
WHERE p.payment_status = 'Paid'
GROUP BY a.attendee_id, a.full_name, a.city
ORDER BY total_spent DESC;

-- Query 7: City-wise venue count and total capacity
SELECT city, COUNT(venue_id) AS total_venues, SUM(max_capacity) AS combined_capacity
FROM Venues
GROUP BY city
ORDER BY combined_capacity DESC;

-- Query 8: High-revenue events (Revenue > PKR 5,000 using HAVING)
SELECT e.event_name, e.category, SUM(p.amount_paid) AS revenue
FROM Events e
JOIN Tickets t ON e.event_id = t.event_id
JOIN Registrations r ON t.ticket_id = r.ticket_id
JOIN Payments p ON r.registration_id = p.registration_id
WHERE p.payment_status = 'Paid'
GROUP BY e.event_id, e.event_name, e.category
HAVING SUM(p.amount_paid) > 5000;

-- Query 9: Average, lowest, and highest ticket price by event category
SELECT e.category, CAST(AVG(t.price) AS DECIMAL(10,2)) AS avg_ticket_price, MIN(t.price) AS lowest_price, MAX(t.price) AS highest_price
FROM Events e
JOIN Tickets t ON e.event_id = t.event_id
GROUP BY e.category;

-- Query 10: Pending or Refunded transactions requiring follow-up
SELECT r.registration_id, a.full_name, a.phone, e.event_name, r.booking_status, p.amount_paid, p.payment_status
FROM Registrations r
JOIN Attendees a ON r.attendee_id = a.attendee_id
JOIN Tickets t ON r.ticket_id = t.ticket_id
JOIN Events e ON t.event_id = e.event_id
JOIN Payments p ON r.registration_id = p.registration_id
WHERE p.payment_status IN ('Pending', 'Refunded');

-- Query 11: Events with zero confirmed ticket sales
SELECT e.event_id, e.event_name, e.event_date, e.status
FROM Events e
WHERE e.event_id NOT IN (
    SELECT DISTINCT t.event_id
    FROM Tickets t
    JOIN Registrations r ON t.ticket_id = r.ticket_id
    WHERE r.booking_status = 'Confirmed'
);