# Student Attendance Application

Flutter app for managing students and taking daily attendance (HKBK Task 02).

## Features
- Add, edit and delete students (validation, duplicate roll number check)
- Mark Present or Absent for any date, plus "mark all"
- Date-wise attendance records
- Attendance percentage per student, per day and overall
- Search by name or roll number, filter by section or "Below 75%"
- Dashboard with a 7-day chart and a "Needs attention" list
- Works offline, with local SQLite storage

## Tech stack
Flutter, Dart, Riverpod, sqflite (SQLite), fl_chart

## Setup
    flutter pub get
    flutter run

## Structure
- lib/core: theme and colours
- lib/models: Student model
- lib/data: SQLite database
- lib/providers.dart: Riverpod state
- lib/screens: Home, Attendance, Students, Records
- lib/widgets: shared widgets

## Build APK
    flutter build apk --release

## Notes
No backend or API keys are needed. All data stays on the device.

## Screenshots

![Home](screenshots/home.png)
![Attendance](screenshots/attendance.png)
![Students](screenshots/students.png)
![Records](screenshots/records.png)