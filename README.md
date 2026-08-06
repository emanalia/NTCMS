# NTCMS — National Tech Competition Management System

> A full database-backed desktop application to manage national technology competitions — built as a Database Systems course project.

---

## 📌 Overview

**NTCMS** is a comprehensive management system for **TechArena Pakistan**, a non-profit conducting annual national-level tech competitions. The system solves real problems — lost registrations, payment confusion, judge assignment conflicts, and accommodation errors — by replacing manual tracking with a structured relational database and a Windows Forms desktop interface.

Built by: **Eman Alia & Syeda Kaiynat Zehra** — BSCS F24-A.
Course: **Database Systems** — May 2026

---

## 🗂️ What It Manages

| Module | Description |
|---|---|
| 👤 Users | Admins, Judges, Participants, Sponsors — all roles with login |
| 🏆 Events | Competition creation, scheduling, venue assignment |
| 📝 Registrations | Individual & team sign-ups with payment tracking |
| ⚖️ Scoring | Judge evaluations per event |
| 🧑‍⚖️ Judge Assignment | Admin-controlled judge-to-event matching by expertise |
| 🏨 Accommodation | Room bookings for outstation participants |
| 💰 Sponsorship | Sponsor packages and financial tracking |
| 💳 Payments | Centralized transaction records |

---

## 🛠️ Tech Stack

![SQL](https://img.shields.io/badge/MySQL-4479A1?style=flat&logo=mysql&logoColor=white)
![C#](https://img.shields.io/badge/C%23-239120?style=flat&logo=csharp&logoColor=white)
![.NET](https://img.shields.io/badge/.NET_10-512BD4?style=flat&logo=dotnet&logoColor=white)
![Visual Studio](https://img.shields.io/badge/Visual_Studio-5C2D91?style=flat&logo=visualstudio&logoColor=white)

- **Backend:** MySQL — 14 normalized relational tables
- **Frontend:** C# Windows Forms (.NET 10) built in Visual Studio
- **Connectivity:** Microsoft.Data.SqlClient for DB connection

---

## 🗄️ Database Design

### 14 Tables
```
User            → parent entity (all roles)
users_login     → authentication (separated for security)
Participant     → specialization of User
Judge           → specialization of User
Sponsor         → specialization of User
Venue           → competition locations with capacity
Event           → core competition activities
Registration    → participant event sign-ups + payment
Score           → judge evaluations per event
Assigned        → judge-to-event assignments (M:N)
Accommodate     → room bookings for participants
Accommodation   → room inventory
Sponsorship     → sponsor-to-event financial packages
Payments        → centralized transaction records
```

### Normalization
- ✅ **1NF** — All attributes atomic, no repeating groups
- ✅ **2NF** — No partial dependencies (all non-keys depend on full PK)
- ✅ **3NF** — No transitive dependencies

### Key Relationships
- User → Participant / Judge / Sponsor *(1:1 specialization)*
- Event → Registration *(1:M)*
- Judge ↔ Event via Assigned *(M:N)*
- Participant → Accommodation via Accommodate *(M:N)*
- Sponsor → Event via Sponsorship *(M:N)*

---

## 📁 Repository Structure

```
NTCMS/
│
├── sql/
│   ├── NTCMS_SQL_READY_FOR_SUBMISSION.sql   ← Full schema (14 tables)
│   └── ntcms.sql                            ← Working version with sample data
│
├── forms/
│   ├── DatabaseConnection.cs                ← DB connection handler
│   ├── Form1.cs / Form1.Designer.cs         ← Main application form
│   └── NTCMS_forms.csproj                   ← .NET project file
│
├── docs/
│   └── NTCMS_Complete_Project_Report.docx   ← Full report (ERD, RM, Normalization)
│
└── README.md
```

---

## 🚀 How to Run

### Database Setup
```sql
-- 1. Open MySQL Workbench or any MySQL client
-- 2. Run the SQL file:
source NTCMS_SQL_READY_FOR_SUBMISSION.sql

-- This creates the database, all 14 tables, and relationships
```

### Windows Forms App
```
1. Open NTCMS_forms.slnx in Visual Studio 2022+
2. Update the connection string in DatabaseConnection.cs:
   → Change server, username, password to match your MySQL setup
3. Press F5 to build and run
```

---

## 📊 Sample Queries Included

```sql
-- Get all participants registered for a specific event
-- Find judges assigned to events matching their expertise
-- Generate revenue report per event
-- List all accommodation bookings with room details
-- View scoring summary per participant
```
*(Full queries in the SQL file and project report)*

---

## 📄 Documentation

The full project report includes:
- Case study & background (TechArena Pakistan)
- Requirements engineering (12 functional requirements)
- Entity Relationship Model & Diagram
- Relational Model
- Normalization walkthrough (1NF → 2NF → 3NF)
- SQL implementation with sample queries
- System architecture

---

## 👩‍💻 Authors

| Name | Roll No |
|---|---|
| Eman Alia | 006062/BSCS/F24-A |
| Syeda Kaiynat Zehra | 006057/BSCS/F24-A |


**Course:** Database Systems.
