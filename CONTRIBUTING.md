# Contributing to SINCOS Mobile

Thank you for helping to improve SINCOS. This guide explains how to propose a
change.

## Development setup

1. Install Flutter 3.41 or newer and run `flutter doctor`.
2. Clone the repository and run `flutter pub get`.
3. Start the SINCOS backend locally, or point the app at a hosted API with
   `--dart-define=API_BASE_URL=...` (see the README).

## Workflow

1. Open an issue first for anything larger than a small fix, so the approach
   can be agreed before you write code.
2. Create a branch from `main`, for example `feat/logbook-attachments` or
   `fix/geofence-accuracy`.
3. Keep each pull request focused on one change.
4. Before you push, run:

   ```bash
   dart format lib test
   flutter analyze
   flutter test
   ```

5. Add an entry under **Unreleased** in `CHANGELOG.md` for user-facing changes.
6. Open a pull request and fill in the template.

## Conventions

- **Structure:** each screen has a `*_page.dart` file (state and data loading)
  and a `*_widgets.dart` file (presentational widgets). Network calls belong in
  `lib/services/` only.
- **Language:** UI text is in Bahasa Indonesia. Code comments, commit messages
  and documentation are in English.
- **Comments:** explain *why*, not *what*. Document public classes and
  non-obvious business rules, especially rules that must match the web app.
- **Commits:** use [Conventional Commits](https://www.conventionalcommits.org/),
  for example `feat: add logbook attachments` or `fix: keep check-in button
  disabled outside the geofence`.

## Reporting bugs

Use the bug report template. Remove passwords, tokens and personal data from
screenshots and logs.
