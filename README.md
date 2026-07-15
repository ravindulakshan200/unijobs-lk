# UniJobs LK

A multilingual Flutter job application tracker designed for students to save, organise, track, and manage internships and job opportunities.

## Problem Addressed

Students often find jobs across LinkedIn, company websites, and job portals but lack one place to organise deadlines, statuses, skills, and application progress. UniJobs LK provides a centralized, local-first solution to manage the entire application lifecycle.

## Main Features

- **Quick Job Saving**: Paste a job link and organize it later with basic details.
- **URL Normalization & Duplicate Detection**: Automatically cleans URLs and prevents saving the same job twice.
- **Application Status Tracker**: Move jobs through stages: Saved, Applied, Interview, Offer, Rejected.
- **Dashboard Statistics**: Visual overview of your application progress and upcoming deadlines.
- **Advanced Filters & Sorting**: Filter by category, location, skills, status, or deadline.
- **Skill-Match Scoring**: Automatically calculates how well your profile skills match a job's requirements.
- **Deadline Reminders**: Set local notifications to never miss an application closing date.
- **Multilingual Support**: Full support for English, Sinhala (සිංහල), and Tamil (தமிழ்).
- **Export Progress**: Generate CSV or PDF reports of your job application history.
- **Privacy First**: All data is stored locally on your device using SQLite.

## Technologies

- **Flutter & Dart**: Cross-platform mobile development.
- **SQLite (sqflite)**: Local persistent storage.
- **flutter_local_notifications**: For deadline alerts.
- **timezone**: For accurate notification scheduling.
- **share_plus**: For sharing progress summaries.
- **pdf & csv**: For data export features.

## Project Structure

```
lib/
├── constants/      # App-wide constants (languages, statuses)
├── database/       # SQLite database logic
├── localization/   # Translation maps and localization service
├── models/         # Data models (Job, StudentProfile, etc.)
├── screens/        # UI screens (Home, Details, Tracker, etc.)
├── services/       # Business logic (Notification, Export, Session)
├── utils/          # Utility functions and design constants
└── widgets/        # Reusable UI components
```

## Getting Started

### Prerequisites

- Flutter SDK
- Android Studio / VS Code with Flutter extension
- Android device or emulator (API 23+)

### Installation

1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Run `flutter analyze` to check for issues.
4. Run `flutter test` to verify logic.
5. Run `flutter run` to launch the app.

### Android Build Instructions

- **Debug APK**: `flutter build apk --debug`
- **Release APK**: `flutter build apk --release` (Requires signing configuration)
- **App Bundle**: `flutter build appbundle --release`

## Privacy

- **Local Storage**: All profile and job data are stored locally on your device.
- **No Cloud Account**: The application does not require or support cloud accounts for data storage.
- **External Links**: Job links open in your device's external browser.
- **Notifications**: Reminders are local device notifications and do not involve external servers.

## Future Improvements

- Cloud backup/sync options.
- "Share-to-UniJobs" Android intent integration.
- Automated job metadata extraction from links.
- Interview notes and calendar integration.

## License

Licensing to be decided.
