# Project Dependencies

This document lists all third-party packages added to `app/pubspec.yaml`, their role, and the reason they were selected.

---

## Active Dependencies

### `flutter_localizations` & `intl` (v0.20.3)
- **Role:** Official Flutter internationalization (i18n) and `.arb` localization code generation.
- **Why:** Keeps all UI text centralized in `app/lib/l10n/app_en.arb` and `app_fi.arb` with zero hardcoded strings in widgets.

### `material_ui` (v1.1.0)
- **Role:** Flutter 3.47+ Material 3 UI package.
- **Why:** Provides Material 3 widgets (`AppBar`, `NavigationBar`, `ThemeData`, `ColorScheme`) without deprecated `flutter/material.dart` imports.

### `sqflite` (v2.4.2) & `path` (v1.9.1)
- **Role:** On-device SQLite relational database engine and safe cross-platform file path joining.
- **Why:** Stores normalized gym tables (groups, exercises, templates, sessions, variable-length sets) offline with fast history and latest-performance queries.

### `provider` (v6.1.5+1)
- **Role:** Reactive state management (`ChangeNotifierProvider` / `MultiProvider`).
- **Why:** Connects domain repositories to Flutter screens cleanly without boilerplate and supports straightforward dependency injection in tests.

### `path_provider` (v2.1.6), `share_plus` (v13.3.1), `file_picker` (v13.6.3)
- **Role:** Cross-platform temporary file paths, native OS share sheet, and local file picker.
- **Why:** Enables exporting Excel-compatible UTF-8 CSV backups directly to Drive/email/files and importing CSV workout files on mobile and desktop without a backend.

### `fl_chart` (v1.2.0)
- **Role:** Native Flutter charting library.
- **Why:** Renders the dual-axis Exercise Progress Chart (total reps as bars, max weight in kg as a line) using `AppTheme` colors without heavy webviews.

### `sqflite_common_ffi` (v2.4.0, dev dependency)
- **Role:** Desktop/FFI SQLite driver for running real in-memory SQLite queries inside `flutter test`.
- **Why:** Allows unit testing database schema, foreign-key cascades, and repository queries without an emulator.

### `flutter_lints` (v6.0.0, dev dependency)
- **Role:** Static analysis and Dart/Flutter style enforcement.
- **Why:** Catches style, typing, and deprecation issues early via `flutter analyze`.

---

## Planned / Upcoming
*(Added to `app/pubspec.yaml` in upcoming steps as each feature is built.)*

- **Excel / CSV & Sharing:** `excel`, `csv`, `file_picker`, `share_plus`, `path_provider`
- **Charts:** `fl_chart`
