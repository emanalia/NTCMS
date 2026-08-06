-- ============================================================
--  NTCMS — National Tech Competition Management System
--  SQL SERVER T-SQL VERSION (For SSMS)
--  All 14 entities with correct attributes
-- ============================================================

-- Drop if exists
DROP DATABASE IF EXISTS ntcms;
GO

CREATE DATABASE ntcms;
GO

USE ntcms;
GO

-- ============================================================
-- TABLE 1: User (Parent Entity)
-- ============================================================
CREATE TABLE [User] (
    user_id     INT          PRIMARY KEY IDENTITY(1,1),
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    phone       VARCHAR(15)  NOT NULL,
    role        VARCHAR(20)  NOT NULL CHECK (role IN ('admin','participant','judge','sponsor'))
);
GO

-- ============================================================
-- TABLE 2: users_login (Security - separated)
-- ============================================================
CREATE TABLE users_login (
    user_id     INT          PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    password    VARCHAR(100) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES [User](user_id) ON DELETE CASCADE
);
GO

-- ============================================================
-- TABLE 3: Participant (Specialization of User)
-- ============================================================
CREATE TABLE Participant (
    user_id     INT          PRIMARY KEY,
    city        VARCHAR(50)  NOT NULL,
    team_name   VARCHAR(100),
    FOREIGN KEY (user_id) REFERENCES [User](user_id) ON DELETE CASCADE
);
GO

-- ============================================================
-- TABLE 4: Judge (Specialization of User)
-- ============================================================
CREATE TABLE Judge (
    user_id         INT          PRIMARY KEY,
    expertise_area  VARCHAR(100) NOT NULL,
    assigned_by     INT          NOT NULL,
    FOREIGN KEY (user_id)     REFERENCES [User](user_id)  ON DELETE CASCADE,
    FOREIGN KEY (assigned_by) REFERENCES [User](user_id)
);
GO

-- ============================================================
-- TABLE 5: Sponsor (Specialization of User)
-- ============================================================
CREATE TABLE Sponsor (
    sponsor_id      INT          PRIMARY KEY IDENTITY(1,1),
    user_id         INT          NOT NULL UNIQUE,
    company_name    VARCHAR(100),
    sponsor_type    VARCHAR(20)  NOT NULL CHECK (sponsor_type IN ('individual','company')),
    amount_paid     DECIMAL(10,2) DEFAULT 0.00 CHECK (amount_paid >= 0),
    FOREIGN KEY (user_id) REFERENCES [User](user_id) ON DELETE CASCADE
);
GO

-- ============================================================
-- TABLE 6: Venue
-- ============================================================
CREATE TABLE Venue (
    venue_id    INT          PRIMARY KEY IDENTITY(1,1),
    name        VARCHAR(100) NOT NULL,
    type        VARCHAR(20)  NOT NULL CHECK (type IN ('hall','auditorium','lab')),
    location    VARCHAR(150) NOT NULL,
    capacity    INT          NOT NULL CHECK (capacity > 0)
);
GO

-- ============================================================
-- TABLE 7: Event (Core)
-- ============================================================
CREATE TABLE Event (
    event_id            INT           PRIMARY KEY IDENTITY(1,1),
    name                VARCHAR(100)  NOT NULL,
    date                DATE          NOT NULL,
    start_time          TIME,
    end_time            TIME,
    category            VARCHAR(50)   NOT NULL,
    description         TEXT,
    rules               TEXT,
    registration_fee    DECIMAL(8,2)  DEFAULT 0.00 CHECK (registration_fee >= 0),
    max_participants    INT           NOT NULL CHECK (max_participants > 0),
    total_time          INT           DEFAULT 0,
    venue_id            INT,
    created_by          INT,
    FOREIGN KEY (venue_id)   REFERENCES Venue(venue_id),
    FOREIGN KEY (created_by) REFERENCES [User](user_id)
);
GO

-- ============================================================
-- TABLE 8: Registration (M:N Participant ↔ Event)
-- ============================================================
CREATE TABLE Registration (
    registration_id INT  PRIMARY KEY IDENTITY(1,1),
    participant_id  INT  NOT NULL,
    event_id        INT  NOT NULL,
    as_team         VARCHAR(10) DEFAULT 'no' CHECK (as_team IN ('yes','no')),
    payment_status  VARCHAR(20) DEFAULT 'unpaid' CHECK (payment_status IN ('paid','unpaid')),
    UNIQUE (participant_id, event_id),
    FOREIGN KEY (participant_id) REFERENCES Participant(user_id),
    FOREIGN KEY (event_id)       REFERENCES Event(event_id)
);
GO

-- ============================================================
-- TABLE 9: Score (Ternary - Judge + Participant + Event)
-- ============================================================
CREATE TABLE Score (
    score_id        INT           PRIMARY KEY IDENTITY(1,1),
    judge_id        INT           NOT NULL,
    participant_id  INT           NOT NULL,
    event_id        INT           NOT NULL,
    score_value     DECIMAL(5,2)  NOT NULL CHECK (score_value BETWEEN 0 AND 100),
    FOREIGN KEY (judge_id)       REFERENCES Judge(user_id),
    FOREIGN KEY (participant_id) REFERENCES Participant(user_id),
    FOREIGN KEY (event_id)       REFERENCES Event(event_id),
    UNIQUE(judge_id, participant_id, event_id)

);
GO

-- ============================================================
-- TABLE 10: Assigned (M:N Judge ↔ Event)
-- ============================================================
CREATE TABLE Assigned (
    judge_id    INT NOT NULL,
    event_id    INT NOT NULL,
    PRIMARY KEY (judge_id, event_id),
    FOREIGN KEY (judge_id)  REFERENCES Judge(user_id),
    FOREIGN KEY (event_id)  REFERENCES Event(event_id)
);
GO

-- ============================================================
-- TABLE 11: Accommodation (Physical room details)
-- ============================================================
CREATE TABLE Accommodation (
    accommodation_id    INT           PRIMARY KEY IDENTITY(1,1),
    room_number         VARCHAR(10)   NOT NULL UNIQUE,
    cost                DECIMAL(8,2)  NOT NULL CHECK (cost > 0),
    number_of_people    INT           NOT NULL DEFAULT 1
);
GO

-- ============================================================
-- TABLE 12: Accommodate (M:N Participant ↔ Accommodation with booking dates)
-- ============================================================
CREATE TABLE Accommodate (
    participant_id  INT  NOT NULL,
    room_number     VARCHAR(10) NOT NULL,
    check_in        DATE NOT NULL,
    check_out       DATE NOT NULL,
    PRIMARY KEY (participant_id, room_number),
    CHECK (check_out > check_in),
    FOREIGN KEY (participant_id) REFERENCES Participant(user_id),
    FOREIGN KEY (room_number)    REFERENCES Accommodation(room_number)
);
GO

-- ============================================================
-- TABLE 13: Sponsorship (Sponsor packages per event)
-- ============================================================
CREATE TABLE Sponsorship (
    sponsorship_id  INT           PRIMARY KEY IDENTITY(1,1),
    sponsor_id      INT           NOT NULL,
    event_id        INT           NOT NULL,
    package_name    VARCHAR(50)   NOT NULL,
    benefits        TEXT,
    payment_status  VARCHAR(20)   DEFAULT 'pending' CHECK (payment_status IN ('paid','pending','cancelled')),
    FOREIGN KEY (sponsor_id) REFERENCES Sponsor(sponsor_id),
    FOREIGN KEY (event_id)   REFERENCES Event(event_id)
);
GO

-- ============================================================
-- TABLE 14: Payments (CENTRAL - All financial transactions)
-- ============================================================
CREATE TABLE Payments (
    payment_id              INT           PRIMARY KEY IDENTITY(1,1),
    sponsor_id              INT,
    participant_id          INT,
    event_id                INT           NOT NULL,
    date                    DATE          NOT NULL,
    purpose                 VARCHAR(30)   NOT NULL CHECK (purpose IN ('registration','accommodation','sponsorship')),
    amount_paid             DECIMAL(10,2) NOT NULL CHECK (amount_paid > 0),
    payment_method          VARCHAR(50)   NOT NULL,
    accommodation_charges   DECIMAL(10,2) DEFAULT 0.00,
    total_revenue           DECIMAL(15,2) DEFAULT 0.00,
    funds_received          DECIMAL(15,2) DEFAULT 0.00,
    FOREIGN KEY (sponsor_id)     REFERENCES Sponsor(sponsor_id),
    FOREIGN KEY (participant_id) REFERENCES Participant(user_id),
    FOREIGN KEY (event_id)       REFERENCES Event(event_id)
);
GO

-- ============================================================
-- SAMPLE DATA
-- ============================================================

-- Users
INSERT INTO [User] (name, email, phone, role) VALUES
('Admin Raza',      'admin@techarena.pk',    '03001111111', 'admin'),
('Sara Khan',       'sara@gmail.com',         '03012345678', 'participant'),
('Ali Hassan',      'ali@gmail.com',          '03023456789', 'participant'),
('Hamza Tariq',     'hamza@gmail.com',        '03034567890', 'participant'),
('Zara Malik',      'zara@gmail.com',         '03045678901', 'participant'),
('Dr. Kamran',      'kamran@nust.edu.pk',     '03056789012', 'judge'),
('Prof. Bilal',     'bilal@fast.edu.pk',      '03067890123', 'judge'),
('Dr. Ayesha',      'ayesha@giki.edu.pk',     '03078901234', 'judge'),
('TechCorp Ltd',    'techcorp@company.com',   '03089012345', 'sponsor'),
('DigiPak',         'digipak@company.com',    '03090123456', 'sponsor');
GO

-- Login credentials
INSERT INTO users_login (user_id, username, password) VALUES
(1,  'admin_raza',    'admin123'),
(2,  'sara_k',        'sara456'),
(3,  'ali_h',         'ali789'),
(4,  'hamza_t',       'ham321'),
(5,  'zara_m',        'zar654'),
(6,  'dr_kamran',     'kam111'),
(7,  'prof_bilal',    'bil222'),
(8,  'dr_ayesha',     'aye333'),
(9,  'techcorp',      'tech999'),
(10, 'digipak',       'digi888');
GO

-- Participants
INSERT INTO Participant (user_id, city, team_name) VALUES
(2, 'Lahore',     'ByteBusters'),
(3, 'Karachi',    'CodeStorm'),
(4, 'Islamabad',  'ByteBusters'),
(5, 'Peshawar',   'NeuralNinjas');
GO

-- Judges
INSERT INTO Judge (user_id, expertise_area, assigned_by) VALUES
(6, 'Artificial Intelligence', 1),
(7, 'Web Development',         1),
(8, 'Robotics',                1);
GO

-- Sponsors
INSERT INTO Sponsor (user_id, company_name, sponsor_type, amount_paid) VALUES
(9,  'TechCorp Ltd',  'company',    500000.00),
(10, 'DigiPak',       'company',    250000.00);
GO

-- Venues
INSERT INTO Venue (name, type, location, capacity) VALUES
('NUST Auditorium',   'auditorium', 'Islamabad', 500),
('FAST CS Lab',       'lab',        'Lahore',    100),
('GIKI Main Hall',    'hall',       'Topi',      300);
GO

-- Events
INSERT INTO Event (name, date, start_time, end_time, category, description, rules, registration_fee, max_participants, total_time, venue_id, created_by) VALUES
('National Hackathon 2024',   '2024-03-15', '09:00:00', '21:00:00', 'Hackathon',  'Build a working prototype in 12 hours', 'No plagiarism. Teams of 2-4.', 500.00,  200, 720, 1, 1),
('AI Challenge 2024',         '2024-03-16', '10:00:00', '16:00:00', 'AI/ML',      'Train a model on provided dataset',     'Use only allowed libraries.',  300.00,  100, 360, 1, 1),
('Robotics Showdown',         '2024-03-17', '09:00:00', '17:00:00', 'Robotics',   'Build and race autonomous robots',      'Bots must be self-built.',     400.00,   50, 480, 3, 1),
('Web Dev Sprint',            '2024-03-18', '10:00:00', '15:00:00', 'Web Dev',    'Build a full-stack web app in 5 hours', 'Must use provided APIs.',      200.00,   80, 300, 2, 1);
GO

-- Registrations
INSERT INTO Registration (participant_id, event_id, as_team, payment_status) VALUES
(2, 1, 'yes',  'paid'),
(2, 2, 'no',   'paid'),
(3, 1, 'yes',  'paid'),
(3, 4, 'no',   'unpaid'),
(4, 1, 'yes',  'paid'),
(5, 2, 'no',   'paid'),
(5, 3, 'no',   'unpaid');
GO

-- Judge Assignments
INSERT INTO Assigned (judge_id, event_id) VALUES
(6, 1), (6, 2),
(7, 1), (7, 4),
(8, 3);
GO

-- Scores
INSERT INTO Score (judge_id, participant_id, event_id, score_value) VALUES
(6, 2, 2, 87.00),
(6, 5, 2, 91.00),
(6, 2, 1, 78.00),
(6, 3, 1, 82.00),
(7, 2, 1, 85.00),
(7, 3, 1, 79.00),
(7, 3, 4, 88.00),
(8, 5, 3, 74.00);
GO

-- Accommodation
INSERT INTO Accommodation (room_number, cost, number_of_people) VALUES
('R101', 2000.00, 2),
('R102', 2000.00, 2),
('R201', 3000.00, 1),
('R202', 3000.00, 1);
GO

-- Accommodate (Bookings)
INSERT INTO Accommodate (participant_id, room_number, check_in, check_out) VALUES
(2, 'R101', '2024-03-14', '2024-03-18'),
(5, 'R102', '2024-03-14', '2024-03-18'),
(3, 'R201', '2024-03-14', '2024-03-16');
GO

-- Sponsorships
INSERT INTO Sponsorship (sponsor_id, event_id, package_name, benefits, payment_status) VALUES
(1, 1, 'Gold',   'Logo on banner, 2 booths, MC mention',        'paid'),
(1, 2, 'Silver', 'Logo on banner, 1 booth',                     'pending'),
(2, 1, 'Bronze', 'Logo on website',                             'paid'),
(2, 3, 'Gold',   'Logo on banner, 2 booths, prize sponsorship', 'pending');
GO

-- Payments
INSERT INTO Payments (sponsor_id, participant_id, event_id, date, purpose, amount_paid, payment_method, accommodation_charges, total_revenue, funds_received) VALUES
(NULL, 2, 1, '2024-02-20', 'registration',   500.00,     'JazzCash',   0.00,    22500.00,   15000.00),
(NULL, 2, 2, '2024-02-20', 'registration',   300.00,     'JazzCash',   0.00,    8400.00,    8400.00),
(NULL, 2, 1, '2024-03-13', 'accommodation',  8000.00,    'Bank',       8000.00, 0.00,       8000.00),
(NULL, 3, 1, '2024-02-22', 'registration',   500.00,     'EasyPaisa',  0.00,    22500.00,   22500.00),
(NULL, 4, 1, '2024-02-22', 'registration',   500.00,     'JazzCash',   0.00,    22500.00,   22500.00),
(NULL, 5, 2, '2024-02-25', 'registration',   300.00,     'Bank',       0.00,    8400.00,    8400.00),
(NULL, 5, 1, '2024-03-13', 'accommodation',  8000.00,    'Bank',       8000.00, 0.00,       8000.00),
(1,   NULL, 1, '2024-02-10', 'sponsorship', 500000.00,   'Bank',       0.00,    750000.00,  500000.00),
(2,   NULL, 1, '2024-02-12', 'sponsorship', 250000.00,   'Cheque',     0.00,    750000.00,  250000.00);
GO

--SHOW ALL THE TABLES
SELECT * FROM [User];
SELECT * FROM users_login;
SELECT * FROM Participant;
SELECT * FROM Judge;
SELECT * FROM Sponsor;
SELECT * FROM Venue;
SELECT * FROM Event;
SELECT * FROM Registration;
SELECT * FROM Score;
SELECT * FROM Assigned;
SELECT * FROM Accommodation;
SELECT * FROM Accommodate;
SELECT * FROM Sponsorship;
SELECT * FROM Payments;
GO
-- ============================================================
--  QUERIES
-- ============================================================

-- Q1: Basic SELECT with WHERE and ORDER BY
SELECT u.name, p.city, p.team_name
FROM [User] u
JOIN Participant p ON u.user_id = p.user_id
WHERE p.city != 'Islamabad'
ORDER BY p.city ASC;
GO

-- Q2: INNER JOIN - Events with Venues
SELECT e.event_id, e.name AS event_name, e.date, e.category,
       v.name AS venue_name, v.location, v.capacity
FROM Event e
INNER JOIN Venue v ON e.venue_id = v.venue_id
ORDER BY e.date;
GO

-- Q3: Multiple JOINs (4 tables) - Registrations
SELECT r.registration_id,
       u.name AS participant_name,
       e.name AS event_name,
       r.as_team,
       r.payment_status
FROM Registration r
INNER JOIN Participant p ON r.participant_id = p.user_id
INNER JOIN [User]        u ON p.user_id        = u.user_id
INNER JOIN Event       e ON r.event_id       = e.event_id
ORDER BY r.registration_id;
GO

-- Q4: Complex JOIN (5 tables) - Scores
SELECT u_j.name  AS judge_name,
       u_p.name  AS participant_name,
       e.name    AS event_name,
       s.score_value
FROM Score s
INNER JOIN Judge       j   ON s.judge_id       = j.user_id
INNER JOIN [User]      u_j ON j.user_id        = u_j.user_id
INNER JOIN Participant p   ON s.participant_id = p.user_id
INNER JOIN [User]      u_p ON p.user_id        = u_p.user_id
INNER JOIN Event       e   ON s.event_id       = e.event_id
ORDER BY e.name, s.score_value DESC;
GO

-- Q5: LEFT JOIN - All Participants with Scores
SELECT u.name AS participant_name, e.name AS event_name,
       ISNULL(CAST(s.score_value AS VARCHAR), 'Not scored yet') AS score
FROM Participant p
LEFT JOIN [User]        u ON p.user_id   = u.user_id
LEFT JOIN Registration r ON p.user_id    = r.participant_id
LEFT JOIN Event         e ON r.event_id  = e.event_id
LEFT JOIN Score         s ON s.participant_id = p.user_id AND s.event_id = e.event_id;
GO

-- Q6: RIGHT JOIN - All Events with Registration Count
SELECT e.name AS event_name, e.category,
       COUNT(r.registration_id) AS total_registrations
FROM Registration r
RIGHT JOIN Event e ON r.event_id = e.event_id
GROUP BY e.event_id, e.name, e.category
ORDER BY total_registrations DESC;
GO

-- Q7: GROUP BY with Aggregates - Score Statistics
SELECT u.name          AS participant_name,
       e.name          AS event_name,
       COUNT(s.score_id)           AS total_scores_received,
       ROUND(AVG(s.score_value),2) AS average_score,
       MAX(s.score_value)          AS highest_score,
       MIN(s.score_value)          AS lowest_score
FROM Score s
JOIN Participant p ON s.participant_id = p.user_id
JOIN [User]      u ON p.user_id        = u.user_id
JOIN Event       e ON s.event_id       = e.event_id
GROUP BY s.participant_id, s.event_id, u.name, e.name
ORDER BY average_score DESC;
GO

-- Q8: HAVING - Events with Multiple Judges
SELECT e.name AS event_name, COUNT(a.judge_id) AS judge_count
FROM Assigned a
JOIN Event e ON a.event_id = e.event_id
GROUP BY a.event_id, e.name
HAVING COUNT(a.judge_id) > 1;
GO

-- Q9: SUM with CASE WHEN - Revenue Breakdown
SELECT e.name AS event_name,
       SUM(py.amount_paid)                          AS total_collected,
       SUM(CASE WHEN py.purpose = 'registration'
                THEN py.amount_paid ELSE 0 END)     AS from_registrations,
       SUM(CASE WHEN py.purpose = 'sponsorship'
                THEN py.amount_paid ELSE 0 END)     AS from_sponsors,
       SUM(CASE WHEN py.purpose = 'accommodation'
                THEN py.amount_paid ELSE 0 END)     AS from_accommodation
FROM Payments py
JOIN Event e ON py.event_id = e.event_id
GROUP BY py.event_id, e.name
ORDER BY total_collected DESC;
GO

-- Q10: Unpaid Participants
SELECT u.name AS participant_name, e.name AS event_name, r.payment_status
FROM Registration r
JOIN Participant p ON r.participant_id = p.user_id
JOIN [User]      u ON p.user_id        = u.user_id
JOIN Event       e ON r.event_id       = e.event_id
WHERE r.payment_status = 'unpaid';
GO

-- Q11: Subquery - Above Average Scores
SELECT DISTINCT u.name AS participant_name
FROM Score s
JOIN Participant p ON s.participant_id = p.user_id
JOIN [User]      u ON p.user_id        = u.user_id
WHERE s.score_value > (
    SELECT AVG(score_value) FROM Score
);
GO

-- Q12: Subquery - Above Average Fee Events
SELECT name, category, registration_fee
FROM Event
WHERE registration_fee > (
    SELECT AVG(registration_fee) FROM Event
)
ORDER BY registration_fee DESC;
GO

-- Q13: Correlated Subquery - Top Scorer per Event
SELECT e.name AS event_name, u.name AS top_scorer, s.score_value AS top_score
FROM Score s
JOIN Participant p ON s.participant_id = p.user_id
JOIN [User]      u ON p.user_id        = u.user_id
JOIN Event       e ON s.event_id       = e.event_id
WHERE s.score_value = (
    SELECT MAX(s2.score_value)
    FROM Score s2
    WHERE s2.event_id = s.event_id
);
GO

-- Q14: CASE WHEN - Sponsorship Status
SELECT sp.package_name,
       u.name AS sponsor_name,
       e.name AS event_name,
       sp.payment_status,
       CASE
           WHEN sp.payment_status = 'paid'      THEN 'Confirmed Sponsor'
           WHEN sp.payment_status = 'pending'   THEN 'Awaiting Payment'
           WHEN sp.payment_status = 'cancelled' THEN 'Deal Cancelled'
           ELSE 'Unknown'
       END AS sponsor_status
FROM Sponsorship sp
JOIN Sponsor s ON sp.sponsor_id = s.sponsor_id
JOIN [User]  u ON s.user_id     = u.user_id
JOIN Event   e ON sp.event_id   = e.event_id;
GO

-- Q15: CASE WHEN - Score Grading
SELECT u.name AS participant_name,
       e.name AS event_name,
       s.score_value,
       CASE
           WHEN s.score_value >= 90 THEN 'A — Outstanding'
           WHEN s.score_value >= 80 THEN 'B — Very Good'
           WHEN s.score_value >= 70 THEN 'C — Good'
           WHEN s.score_value >= 60 THEN 'D — Average'
           ELSE                          'F — Below Average'
       END AS grade
FROM Score s
JOIN Participant p ON s.participant_id = p.user_id
JOIN [User]      u ON p.user_id        = u.user_id
JOIN Event       e ON s.event_id       = e.event_id
ORDER BY s.score_value DESC;
GO

-- Q16: String Functions
SELECT user_id,
       UPPER(name)                                    AS name_uppercase,
       LOWER(email)                                   AS email_lower,
       CONCAT(name, ' (', role, ')')                  AS display_label,
       LEN(name)                                      AS name_length,
       SUBSTRING(email, 1, CHARINDEX('@', email)-1)   AS email_username
FROM [User]
WHERE role IN ('judge','admin')
ORDER BY name;
GO

-- Q17: Date Functions
SELECT name AS event_name,
       date,
       DATEDIFF(DAY, CAST(GETDATE() AS DATE), date)   AS days_from_today,
       DATENAME(WEEKDAY, date)                        AS event_day,
       DATENAME(MONTH, date)                          AS event_month,
       YEAR(date)                                     AS event_year
FROM Event
ORDER BY date;
GO

-- Q18: Date Math - Accommodation Costs
SELECT u.name AS participant_name,
       ac.room_number,
       acm.check_in,
       acm.check_out,
       DATEDIFF(DAY, acm.check_in, acm.check_out)      AS nights_stayed,
       ac.cost                                          AS cost_per_night,
       DATEDIFF(DAY, acm.check_in, acm.check_out) * ac.cost AS total_cost
FROM Accommodate acm
JOIN Participant    p  ON acm.participant_id = p.user_id
JOIN [User]         u  ON p.user_id          = u.user_id
JOIN Accommodation  ac ON acm.room_number    = ac.room_number;
GO

-- Q19: GROUP BY - Participants per City
SELECT p.city,
       COUNT(p.user_id) AS total_participants
FROM Participant p
GROUP BY p.city
ORDER BY total_participants DESC;
GO

-- Q20: Judge Workload
SELECT u.name AS judge_name,
       j.expertise_area,
       COUNT(a.event_id) AS events_assigned
FROM Assigned a
JOIN Judge j ON a.judge_id = j.user_id
JOIN [User]  u ON j.user_id = u.user_id
GROUP BY a.judge_id, u.name, j.expertise_area
ORDER BY events_assigned DESC;
GO

-- Q21: DYNAMIC QUERY USING VARIABLES (Demonstrates parameterized searching)


DECLARE @City VARCHAR(50);

SET @City = 'Lahore';

SELECT *
FROM Participant
WHERE city = @City;
GO


-- Q22: (update) Update registration payment status
UPDATE Registration
SET payment_status = 'paid'
WHERE registration_id = 4;

SELECT *
FROM Registration
WHERE registration_id = 4;
GO



-- Q23:(DELETE) Delete a sponsorship package
DELETE FROM Sponsorship
WHERE sponsorship_id = 4;
SELECT *
FROM Sponsorship;
GO

-- ============================================================
-- TRANSACTION 
-- ============================================================
--UPDATE with ROLLBACK
 --Demonstrates transaction control and undoing changes
BEGIN TRANSACTION;

UPDATE Registration
SET payment_status = 'paid'
WHERE registration_id = 4;

SELECT *
FROM Registration
WHERE registration_id = 4;

ROLLBACK;

SELECT *
FROM Registration
WHERE registration_id = 4;
GO
-------
--DELETE with ROLLBACK
--Demonstrates transaction control and restoring deleted data
BEGIN TRANSACTION;

DELETE FROM Sponsorship
WHERE sponsorship_id = 4;

SELECT *
FROM Sponsorship;

ROLLBACK;

SELECT *
FROM Sponsorship;
GO
-- ============================================================

-- Check all tables created
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'dbo' ORDER BY TABLE_NAME;
GO

-- Count records in each table
-- Count records in each table

SELECT 'Users: ' + CAST(COUNT(*) AS VARCHAR) AS TableCount 
FROM [User];

SELECT 'Participants: ' + CAST(COUNT(*) AS VARCHAR) AS TableCount
FROM Participant;

SELECT 'Events: ' + CAST(COUNT(*) AS VARCHAR) AS TableCount
FROM Event;

SELECT 'Registrations: ' + CAST(COUNT(*) AS VARCHAR) AS TableCount
FROM Registration;

SELECT 'Scores: ' + CAST(COUNT(*) AS VARCHAR) AS TableCount
FROM Score;

SELECT 'Payments: ' + CAST(COUNT(*) AS VARCHAR) AS TableCount
FROM Payments;
GO

-- ============================================================
--                        END 
-- ============================================================