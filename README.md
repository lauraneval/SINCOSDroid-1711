<p align="center">
  <img src="assets/sincos_logo.png" alt="SINCOS" height="96">
</p>

<h1 align="center">SINCOS Mobile</h1>

<p align="center">
  <b>Smart Internship Ecosystem</b>, a mobile app for managing and monitoring internships at<br>
  PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala
</p>

<p align="center">
  <a href="https://github.com/lauraneval/SINCOSDroid-1711/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/lauraneval/SINCOSDroid-1711/actions/workflows/ci.yml/badge.svg"></a>
  <a href="https://github.com/lauraneval/SINCOSDroid-1711/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/lauraneval/SINCOSDroid-1711"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Android-3DDC84?logo=android">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-green">
</p>

---

## Download

Signed APKs for every version are on the [Releases page](https://github.com/lauraneval/SINCOSDroid-1711/releases/latest). Most phones need the `arm64-v8a` build; if you are unsure, use the `universal` APK.

## Overview

SINCOS takes an internship from the first application to the final certificate and keeps the whole process paperless. Applicants submit their documents online. Interns check in with GPS and a selfie, keep a daily logbook, and request leave from their phones. Field supervisors review that work and give a final evaluation. Administrators verify applications and issue certificates.

This repository contains the **Flutter mobile client**. It talks to the SINCOS Laravel backend through a REST API secured with Laravel Sanctum. Web and mobile use the same database, so a change made in one appears immediately in the other.

> The user interface is in **Bahasa Indonesia**, the language of its users. The code, comments and documentation are in English.

## Features

| Role | What they can do |
|---|---|
| **Public** | Sign in, submit a new internship application with CV, proposal and cover letter, and ask the FAQ chatbot ("Tanya Kami"). |
| **Intern** | Dashboard. Attendance with GPS geofencing and a watermarked selfie, plus attendance corrections. Daily logbook. Leave and permission requests. Complaints with threaded replies. Evaluation archive with the downloadable internship certificate. Company information and announcements. PDF and Excel exports. Once the internship ends, submissions lock and the account keeps read-only access to the archive. |
| **Field supervisor** | Dashboard. Supervised students with attendance, logbook and evaluation history. Validation of attendance and corrections. Logbook review (approve, request revision or reject). Leave approvals. Complaint responses. Weighted final evaluations, saved as drafts or published. |
| **Admin** | Statistics dashboard. Application verification (accept or reject, reply letter, portal account). Monitoring of attendance, logbooks, leave and complaints. Final evaluations and certificate issuance with a PDF preview. Announcements. Management of the chatbot FAQ. |
| **Super admin** | Management of user accounts, field supervisors and interns (account creation, password reset). |

Every role shares one header with notifications, a profile shortcut and a navigation drawer. The app also has in-app notifications, session persistence ("remember me"), and an automatic return to the login page when the token expires or is revoked.

## Screenshots

| Sign in | Intern dashboard |
|---|---|
| <img src="docs/screenshots/login.png" width="240"> | <img src="docs/screenshots/dashboard.png" width="240"> |

## Tech stack

| Concern | Choice |
|---|---|
| Framework | Flutter 3.41 (Dart 3.11), Material 3 |
| Networking | [`dio`](https://pub.dev/packages/dio) with a shared client that unwraps the API envelope `{success, message, data, meta}` |
| Authentication | Laravel Sanctum bearer tokens stored with [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) |
| Location | [`geolocator`](https://pub.dev/packages/geolocator) for the office geofence check |
| Media and files | [`image_picker`](https://pub.dev/packages/image_picker) (selfie), [`file_picker`](https://pub.dev/packages/file_picker) (documents), [`url_launcher`](https://pub.dev/packages/url_launcher) (exports and certificates) |
| Localisation | `flutter_localizations` and [`intl`](https://pub.dev/packages/intl) (`id_ID`, Western Indonesian Time) |
| Backend | Laravel 12 with Sanctum and MySQL/MariaDB |

## Architecture

```
lib/
├── config/          API base URL (compile-time configurable)
├── constants/       Colour palette and theme tokens
├── models/          Typed models parsed from API responses
├── services/        API access by domain: auth, intern, supervisor, admin,
│                    public registration, location, role routing
├── utils/           Date and score formatters, attachment picker
├── views/
│   ├── common/      Shared header and notification bell
│   ├── login/       Sign-in
│   ├── register/    Public internship application
│   ├── user/        Intern portal
│   ├── pembimbing/  Field supervisor portal
│   ├── admin/       Admin and super admin portal
│   └── peserta_magang/  Intern management (super admin)
└── main.dart        App entry point, locale setup and session restore
```

- **Views** hold the UI. Each screen is split into a `*_page.dart` file (state and data loading) and a `*_widgets.dart` file (presentational widgets).
- **Services** are the only layer that calls the network. They return typed models or plain maps and turn API errors into readable messages.
- **`RoleRouter`** sends a signed-in user to the home page of their role. **`AppNavigator`** handles a global sign-out when any request returns `401`.

## Getting started

### Prerequisites

- Flutter SDK 3.41 or newer (`flutter doctor` should pass)
- An Android emulator, or an Android device with USB debugging enabled
- A running SINCOS backend, either local or hosted

### Install

```bash
git clone https://github.com/lauraneval/SINCOSDroid-1711.git
cd SINCOSDroid-1711
flutter pub get
```

### Configure the API endpoint

The app reads the API base URL at compile time from `API_BASE_URL`, as defined in [`lib/config/api_config.dart`](lib/config/api_config.dart):

| Target | Command |
|---|---|
| Android emulator with a local backend (default) | `flutter run` (uses `http://10.0.2.2:8000/api`) |
| Physical device on the same Wi-Fi | `flutter run --dart-define=API_BASE_URL=http://<LAN-IP>:8000/api` |
| Hosted backend | `flutter run --dart-define=API_BASE_URL=https://sincos.my.id/api` |

When you run the backend locally, start it with `php artisan serve --host=0.0.0.0 --port=8000` so that the emulator and other devices can reach it.

### Build a release APK

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://sincos.my.id/api
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

> **Signing:** release builds are signed with the key described in `android/key.properties` (not committed). If that file is missing, the build falls back to the debug key, which is fine for testing but not for distribution. Tagged releases are built and signed by the [Release workflow](.github/workflows/release.yml).

## Testing and code quality

```bash
flutter analyze   # static analysis with flutter_lints, no issues expected
flutter test      # unit tests (models, formatters) and the app smoke test
dart format .     # standard Dart formatting
```

## Troubleshooting

| Symptom | Fix |
|---|---|
| "Tidak dapat terhubung ke server" on the emulator | Use `10.0.2.2`, not `127.0.0.1` (inside the emulator that address is the emulator itself), or run `adb reverse tcp:8000 tcp:8000`. Make sure the backend listens on `0.0.0.0`. |
| Sign-in returns HTTP 429 | The login endpoint is rate-limited to 10 attempts per minute. Wait a minute and try again. |
| Check-in rejected as outside the radius | Attendance is only accepted inside the office geofence. On the emulator, set the location under *Extended controls → Location*. |
| An exported PDF or certificate does not open | Download links are signed and expire after 10 minutes. Tap the download button again to get a new link. |

## Contributing

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first, and report vulnerabilities privately as described in [SECURITY.md](SECURITY.md). Release history is in [CHANGELOG.md](CHANGELOG.md).

## Related project

The Laravel backend and web dashboard live in a separate repository, **SINCOS-0311**. Its `api.ini` file documents the full REST API contract (endpoints, parameters and response format).

## License

The source code is released under the [MIT License](LICENSE).

The PLN and PLN Indonesia Power names and logos are trademarks of their respective owners and are used only to identify the organisation this system was built for. The MIT License does not cover them.
