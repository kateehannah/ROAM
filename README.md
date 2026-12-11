<<<<<<< HEAD
# roam

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
=======

<div align="center">

# 🏫 ROAM

### Room Organization and Academic Management

**A Flutter-Based Academic Room Management System**

*Organizing academic spaces, simplifying management.*

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)

![Status](https://img.shields.io/badge/Status-In%20Development-F0AD4E?style=flat-square)

**[Overview](#-project-overview) • [Features](#-key-features) • [Technologies](#-technologies-used) • [Setup](#-installation-and-setup) • [Structure](#-project-structure) • [Developers](#-developers)**

</div>

---

## 📋 Project Overview

**ROAM (Room Organization and Academic Management)** is an academic room management application developed using Flutter and Dart, with Supabase-related backend infrastructure.

The project aims to improve the organization, accessibility, and management of academic rooms by providing a centralized digital platform.

ROAM is designed to support academic institutions in managing room-related information while promoting efficient organization and a user-friendly experience.

The application is being developed by a team of five Bachelor of Science in Computer Science students, with responsibilities divided among frontend development, user interface design, and backend development.

### 🎯 Project Objectives

- Provide a centralized platform for organizing academic room information.
- Improve accessibility to room-related data.
- Support efficient academic room management workflows.
- Reduce dependence on manual organization processes.
- Develop an intuitive and accessible application interface.
- Establish a maintainable foundation for future system improvements.

---

## ✨ Key Features

ROAM is currently under development. The following are its primary project focus areas.

| Feature Area | Description |
|-------------|-------------|
| 🏫 **Room Organization** | Supports the organization and management of academic room information. |
| 📚 **Academic Management** | Provides a centralized foundation for academic room-related workflows. |
| 📱 **Application Interface** | Focuses on accessible and intuitive application screens. |
| 🗂️ **Data Management** | Supports structured storage and management of application data. |
| 🔄 **System Integration** | Provides a foundation for connecting frontend components with backend services. |

> **Note:** Specific completed features and workflows will be documented as development progresses.

---

## 📱 Application Screenshots

Screenshots of the ROAM application will be added as the interface and features are finalized.

### Application Interface

| Screen 1 | Screen 2 | Screen 3 |
|:--------:|:--------:|:--------:|
| Screenshot coming soon | Screenshot coming soon | Screenshot coming soon |
| Application interface | Application interface | Application interface |

<!--
Replace the table above with actual screenshots.

Example:

| Login | Dashboard | Room Management |
|:-----:|:---------:|:---------------:|
| ![Login](screenshots/login.png) | ![Dashboard](screenshots/dashboard.png) | ![Rooms](screenshots/rooms.png) |

Create a screenshots/ folder and upload the images
before using the example paths.
-->

---

## 🏗️ System Architecture

ROAM is developed using Flutter for application development and includes Supabase-related infrastructure.

The project is organized around the following architectural responsibilities:

| Layer | Responsibility |
|-------|----------------|
| 🎨 **Presentation Layer** | Application screens, interface components, navigation, and user interactions. |
| ⚙️ **Application Logic** | Coordinates application behavior, user actions, and data operations. |
| 🗄️ **Backend and Data Layer** | Supports backend services, data management, and application integration. |

### Architecture Overview

```text
                 ROAM APPLICATION
                        |
                        v
             +---------------------+
             |   Flutter & Dart    |
             |   User Interface    |
             +---------------------+
                        |
                        v
             +---------------------+
             |  Application Logic  |
             |  & Data Operations  |
             +---------------------+
                        |
                        v
             +---------------------+
             |  Backend Services   |
             |      Supabase       |
             +---------------------+
```

> This diagram illustrates the intended high-level architecture. Actual data flows and backend integrations depend on the current implementation.

---

## 🛠️ Technologies Used

| Layer | Technologies |
|-------|-------------|
| **Frontend** | Flutter, Dart |
| **UI Development** | Flutter Widgets, Material Design |
| **Backend Infrastructure** | Supabase |
| **Database Services** | Supabase-related infrastructure |
| **Version Control** | Git |
| **Repository Hosting** | GitHub |
| **Development Tools** | Visual Studio Code, Android Studio |

### Frontend

**Flutter & Dart**

Flutter is used to develop the application's interface and functionality.

Dart serves as the primary programming language for implementing application screens, navigation, reusable widgets, and application logic.

### User Interface

**Flutter Widgets & Material Design**

The user interface is designed to prioritize readability, consistency, accessibility, and intuitive navigation.

### Backend

**Supabase**

The repository includes Supabase-related files for backend development and configuration.

Backend services and database operations are managed as part of the project's ongoing development.

---

## 🚀 Installation and Setup

Follow these steps to set up ROAM on your local development environment.

### Prerequisites

Ensure the following tools are installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart)
- [Git](https://git-scm.com/)
- [Visual Studio Code](https://code.visualstudio.com/) or [Android Studio](https://developer.android.com/studio)
- Android Emulator or compatible physical device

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

### 4. Verify Flutter Setup

```bash
flutter doctor
```

Resolve any reported issues before running the application.

### 5. Configure Backend Services

Configure any required Supabase connection settings and environment variables according to the application's current implementation.

> **Important:** Never expose private credentials, passwords, or Supabase service-role keys in the repository.

### 6. Run the Application

Connect a compatible device or start an emulator.

```bash
flutter run
```

The application will launch on the selected device when the required configuration is complete.

---

## 📖 Development and Testing

### Run the Application

```bash
flutter run
```

### Analyze Source Code

```bash
flutter analyze
```

### Run Tests

```bash
flutter test
```

### Format Dart Files

```bash
dart format lib/
```

These commands help maintain code quality and support the development process.

---

## 📁 Project Structure

```text
ROAM/
│
├── android/               # Android configuration
├── assets/
│   └── images/            # Application images
│
├── ios/                   # iOS configuration
├── lib/                   # Flutter source code
├── linux/                 # Linux configuration
├── macos/                 # macOS configuration
├── supabase/              # Supabase-related files
├── test/                  # Application tests
├── web/                   # Web configuration
├── windows/               # Windows configuration
│
├── .gitignore             # Git ignored files
├── analysis_options.yaml  # Dart analysis configuration
├── pubspec.yaml           # Dependencies and assets
├── pubspec.lock           # Dependency lock file
└── README.md              # Project documentation
```

---

## 👩‍💻 Developers

ROAM is collaboratively developed by five Computer Science students.

| Name | Role | GitHub |
|------|------|--------|
| **Kate Hannah Bem De Leon** | Frontend Developer | [@kateehannah](https://github.com/kateehannah) |
| **Cindy Pauleen Mortel** | UI Designer | [@cindymortel-cs](https://github.com/cindymortel-cs) |
| **Rechel Umali** | UI Designer | [@rechelalala](https://github.com/rechelalala) |
| **Kurt Andrei Villena** | Backend Developer | [@JosefuMaeda](https://github.com/JosefuMaeda) |
| **Josefu Maeda** | Backend Developer | [@andreiiiizz](https://github.com/andreiiiizz) |

### Development Responsibilities

| Team | Responsibilities |
|------|------------------|
| **Frontend Development** | Implements Flutter screens, navigation, reusable widgets, and frontend integration. |
| **UI Design** | Creates screen layouts, visual components, and consistent interface designs. |
| **Backend Development** | Handles backend functionality, data operations, and service integration. |

### GitHub Contributors

<a href="https://github.com/kateehannah/ROAM/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=kateehannah/ROAM" alt="ROAM GitHub Contributors"/>
</a>

> GitHub contributor images depend on commit history and may not display every team member.

---

## 🔄 Development Status

**ROAM is currently under development.**

The team is working collaboratively on the application's interface, functionality, backend infrastructure, and overall system integration.

Further updates will be documented as development continues.

---

## 📚 Academic Information

**Project Title:** Room Organization and Academic Management (ROAM)

**Program:** Bachelor of Science in Computer Science

**Project Category:** Academic Software Development

**Development Team:** Five Members

**Framework:** Flutter

**Language:** Dart

**Backend Infrastructure:** Supabase

---

## 🤝 Acknowledgments

The ROAM development team would like to acknowledge the guidance and support of their instructors and the collaboration of all team members throughout the development process.

This project provides an opportunity to apply software development concepts, interface design principles, database management, and collaborative programming practices in an academic setting.

---

<div align="center">

### 🏫 ROAM

**Room Organization and Academic Management**

*Organizing academic spaces, one room at a time.*

Developed with Flutter, Dart, and Supabase.

**© 2026 ROAM Development Team**

</div>
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
