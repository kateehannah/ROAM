
<h1 align="center">🏫 ROAM</h1>

<h3 align="center">Room Organization and Academic Management System</h3>

<p align="center">
  <strong>Organizing Academic Spaces, Simplifying Management.</strong>
</p>

<p align="center">
  A Flutter-based academic room management application designed for the College of Informatics and Computing Sciences (CICS) Building of Batangas State University.
</p>

<p align="center">
  <a href="#project-overview">Overview</a> •
  <a href="#key-features">Features</a> •
  <a href="#application-screenshots">Screenshots</a> •
  <a href="#technologies-used">Technologies</a> •
  <a href="#system-architecture">Architecture</a> •
  <a href="#installation-and-setup">Installation</a> •
  <a href="#development-team">Developers</a>
</p>

---

## 📋 Project Overview

**ROAM (Room Organization and Academic Management System)** is a centralized academic room management application developed to improve room scheduling, classroom organization, and accessibility of room-related information within the CICS Building of Batangas State University – The National Engineering University.

The system addresses common academic room management challenges, including scheduling conflicts, difficulty locating classrooms, and fragmented room information.

ROAM provides different functionalities for students, faculty members, and administrators based on their assigned roles.

### Project Objectives

- Provide organized room information, including location, capacity, type, and recorded equipment.
- Allow faculty members to check room availability and submit reservation requests.
- Validate reservation details and identify scheduling conflicts before submission.
- Provide students access to class schedules and assigned classrooms based on their academic block.
- Support room navigation through an interactive floor map and in-app alerts.
- Provide administrators with tools for managing room records, class schedules, and reservation requests.
- Provide prototype interfaces for examination scheduling and facility concern reporting.

---

## ✨ Key Features

| Feature | Description |
|---|---|
| Authentication | Student, Faculty, and Admin portals with email/password login, registration, OTP verification, and password recovery. |
| Class Schedules | Allows students to view recurring schedules based on their assigned academic block. |
| Room Directory | Displays room details, including room type, floor, seating capacity, and recorded equipment. |
| Room Availability | Provides calendar and time-slot views showing class schedules and approved reservations. |
| Room Reservations | Allows faculty members to submit room reservation requests for academic activities. |
| Conflict Checking | Checks reservation details and identifies possible scheduling conflicts. |
| Administrative Approvals | Allows administrators to review, approve, or reject reservation requests. |
| Interactive Floor Map | Allows users to explore five floors, search for rooms, and view room details. |
| ROAM Alert | Provides students with access to announcements and in-app alert records. |
| Examination Scheduling | Provides examination-related interfaces for students, faculty, and administrators. |
| Facility Concerns | Provides interfaces for facility concern reporting and management. |

**Implementation Note:** Examination scheduling and facility concern reporting currently use prototype interfaces with sample or local records. Push notification delivery and a live equipment-condition tracker have not been verified.

### User Roles

| User Role | Functionalities |
|---|---|
| Student | View class schedules, assigned rooms, floor maps, and announcements. |
| Faculty | Browse room availability, submit reservations, and monitor reservation status. |
| Administrator | Manage room records, class schedules, reservation requests, and administrative interfaces. |

---

## 📱 Application Screenshots

The following screenshots showcase the final user interface and major functionalities of ROAM.

### 1. Landing Page and User Access

<p align="center">
  <img src="assets/screenshots/landing-page.png" width="350" alt="ROAM Landing Page">
</p>

### 2. Student Dashboard and Class Schedule

<p align="center">
  <img src="assets/screenshots/student-dashboard.png" width="500" alt="Student Dashboard and Class Schedule">
</p>

### 3. Interactive Floor Map

<p align="center">
  <img src="assets/screenshots/floor-map.png" width="350" alt="Interactive Floor Map">
</p>

### 4. Faculty Room Reservation

<p align="center">
  <img src="assets/screenshots/faculty-reservation.png" width="550" alt="Faculty Room Reservation">
</p>

### 5. Administrator Dashboard and Approvals

<p align="center">
  <img src="assets/screenshots/admin-dashboard.png" width="550" alt="Administrator Dashboard">
</p>

### 6. Examination Schedule and Facility Concerns

<p align="center">
  <img src="assets/screenshots/examination-facility.png" width="550" alt="Examination and Facility Concerns">
</p>

---

## 🏗️ System Architecture

ROAM follows a Flutter-based application architecture integrated with Supabase backend services.

### Architecture Components

| Component | Responsibility |
|---|---|
| Flutter User Interface | Handles user interactions and displays application screens. |
| Service Layer | Handles authentication, room information, and reservation requests. |
| Supabase Flutter SDK | Connects the application to Supabase services. |
| Supabase Auth | Handles user authentication and account sessions. |
| PostgreSQL | Stores structured application information. |

### Architecture Flow

```text
     STUDENTS / FACULTY / ADMIN
                  |
                  v
        FLUTTER USER INTERFACE
                  |
                  v
             SERVICE LAYER
                  |
                  v
         SUPABASE FLUTTER SDK
                  |
           +------+------+
           |             |
           v             v
      SUPABASE AUTH  POSTGRESQL
           |             |
           +------+------+
                  |
                  v
        APPLICATION RESPONSE
                  |
                  v
        UPDATED USER INTERFACE
```

The application communicates with Supabase through HTTPS requests to process authentication, retrieve information, and manage reservation-related operations.

---

## 🗄️ Database Structure

ROAM uses PostgreSQL through Supabase to manage its core application data.

The database consists of four main tables:

| Table | Description |
|---|---|
| `profiles` | Stores user information and assigned roles. |
| `rooms` | Stores room details, including floor number, capacity, and room type. |
| `class_schedules` | Stores subjects, instructors, academic blocks, days, and time slots. |
| `reservations` | Stores reservation requests, selected rooms, purposes, participant counts, statuses, and administrator decisions. |

The tables are connected through primary keys and foreign keys, allowing the system to associate reservations with the correct users and rooms.

---

## 🔗 System Integration

ROAM uses six main integration mechanisms to support communication between the frontend and backend.

1. **Authentication** – Handles registration and sign-in, while a database trigger creates the user profile.
2. **Database Queries** – Retrieves room information and class schedules.
3. **Remote Procedure Calls (RPC)** – Executes database functions for checking room conflicts, retrieving busy time slots, and processing reservation decisions.
4. **Real-Time Streams** – Automatically updates reservation statuses.
5. **Row-Level Security (RLS)** – Controls access to database records based on user permissions.
6. **Database Constraints and Triggers** – Help prevent overlapping reservations and maintain data consistency.

Together, these mechanisms support secure and consistent system operations.

---

## 🛠️ Technologies Used

ROAM was developed using the following programming languages, frameworks, libraries, and development tools.

### Frontend Development

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application framework. |
| Dart | Primary programming language. |
| Google Fonts | Provides application typography, including Poppins. |
| Table Calendar | Provides calendar views for faculty room scheduling. |
| Image Picker | Allows users to select profile images. |
| Dotted Border | Provides dashed border styling. |
| Material UI | Declared interface dependency. |
| Cupertino Icons | Provides icon resources. |

### Backend Development

| Technology | Purpose |
|---|---|
| Supabase | Hosted backend platform. |
| PostgreSQL | Relational database management system. |
| Supabase Auth | Handles email/password authentication and account sessions. |
| Supabase Flutter | Connects Flutter with Supabase database queries, authentication, RPC, and real-time streams. |

### Development Tools

| Tool | Purpose |
|---|---|
| Visual Studio Code | Source code editing and application development. |
| Figma | UI/UX design, interface layouts, and prototyping. |
| Git | Source code version control. |
| GitHub | Repository hosting and team collaboration. |

### Package Dependencies

| Package | Version |
|---|---|
| `supabase_flutter` | ^2.18.3 |
| `google_fonts` | ^9.0.0 |
| `table_calendar` | ^3.3.0 |
| `image_picker` | ^1.2.4 |
| `dotted_border` | ^3.1.0 |
| `material_ui` | ^1.1.0 |
| `cupertino_icons` | ^1.0.8 |
| `flutter_lints` | ^6.0.0 |

---

## 🚀 Installation and Setup

Follow these steps to run ROAM in your local development environment.

### Prerequisites

Make sure you have installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart)
- [Git](https://git-scm.com/)
- [Visual Studio Code](https://code.visualstudio.com/) or [Android Studio](https://developer.android.com/studio)
- Android Emulator or a compatible physical device

### 1. Clone the Repository

```bash
git clone https://github.com/kateehannah/ROAM.git
```

### 2. Navigate to the Project Directory

```bash
cd ROAM
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Supabase

Configure the required Supabase project URL and anon/publishable key according to the application's existing initialization settings.

Make sure the required backend services and database tables are configured before running the application.

**Important:** Never commit private credentials, passwords, or Supabase service-role keys to GitHub.

### 5. Run the Application

Connect an Android device or start an emulator, then execute:

```bash
flutter run
```

---

## 📁 Project Structure

```text
ROAM/
│
├── android/                  # Android configuration
├── assets/
│   ├── images/               # Application images
│   └── screenshots/          # README application screenshots
├── ios/                      # iOS configuration
├── lib/                      # Flutter source code
├── linux/                    # Linux configuration
├── macos/                    # macOS configuration
├── supabase/                 # Supabase-related files
├── test/                     # Application tests
├── web/                      # Web configuration
├── windows/                  # Windows configuration
│
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

---

## 👩‍💻 Development Team

ROAM was collaboratively developed by five third-year Bachelor of Science in Computer Science students from Batangas State University – The National Engineering University, Alangilan Campus.

| Member | Role | GitHub |
|---|---|---|
| Kate Hannah Bem P. De Leon | Frontend Developer | [@kateehannah](https://github.com/kateehannah) |
| Cindy Pauleen R. Mortel | UI Designer | [@cindymortel-cs](https://github.com/cindymortel-cs) |
| Rechel M. Umali | UI Designer | [@rechelalala](https://github.com/rechelalala) |
| Kurt Andrei C. Villena | Backend Developer | [@andreiiiizz](https://github.com/andreiiiizz) |
| Josefu S. Maeda | Backend Developer | [@JosefuMaeda](https://github.com/JosefuMaeda) |

### Team Responsibilities

- **Frontend Development:** Application screens, navigation, user interactions, and frontend integration.
- **UI Design:** Interface layouts, visual components, and user experience.
- **Backend Development:** Database management, authentication, backend functionality, and service integration.

---

## 🎓 Academic Information

| Information | Details |
|---|---|
| Project Title | ROAM: Room Organization and Academic Management System |
| Institution | Batangas State University – The National Engineering University |
| Campus | Alangilan Campus |
| College | College of Informatics and Computing Sciences |
| Program | Bachelor of Science in Computer Science |
| Section | CS 3103 |
| Course | IT 331: Application Development and Emerging Technologies |
| Course Facilitator | Mr. John Glenn Manalo |
| Date | December 2026 |

---

## 🙏 Acknowledgment

The ROAM Development Team would like to express its gratitude to **Mr. John Glenn Manalo**, our course facilitator, for his guidance and support throughout the development of this project.

We also acknowledge Batangas State University – The National Engineering University, College of Informatics and Computing Sciences, for providing us with the opportunity to apply our knowledge and skills in application development.

This project represents our collaborative effort in developing a centralized academic room management solution.

---

<p align="center">
  <strong>ROAM</strong>
  <br>
  Room Organization and Academic Management System
  <br>
  <em>Organizing Academic Spaces, Simplifying Management.</em>
  <br><br>
  Developed with Flutter, Dart, and Supabase.
  <br><br>
  © 2026 ROAM Development Team
</p>
