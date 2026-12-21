# Development Log
# Voima - DevLog

## DATE 2026/12/18 (2h)

### Topics Studied
- Defined personal project scope for **Voima** (offline-first Flutter gym app with Excel/CSV import and export) and audited reusable patterns from *pixel-painter* (`app/` + `docs/` split, `.arb` localization, `AppShell`, ADR style) and *jobs* (`sqflite`, `sqflite_common_ffi`, `Provider`, `fl_chart`).
- Evaluated Flutter folder architectures (Flat Layer-first vs. Scaled Layer-first vs. Feature-first): rejected Feature-first because shared UI primitives (buttons, cards, dialogs) belong in one clear `presentation/widgets/common/` location for a solo project. Chose **Scaled Layer-first** (`domain/`, `data/`, `presentation/`, `l10n/`).
- Confirmed why local SQLite fits variable-length gym sets (2 vs. 4 sets per session) far better than spreadsheet sorting, while keeping open `.csv`/`.xlsx` export as a zero-backend backup and future desktop-to-mobile transfer mechanism.
- Decided on **data-driven freedom** (no hardcoded muscle groups or preset exercises in code): users create and manage their own groups; starter templates can be shared later as plain CSV/Excel files.
- Learned a Flutter 3.47+ (`material_ui`) localization detail: `MaterialApp` requires `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` from `package:material_ui/material_ui.dart` rather than the deprecated `flutter_localizations` delegates.
- Reflected on steering AI effectively: providing clear constraints upfront (`.rules`, ADR format, engineering English, unit tests) and pushing back immediately when a proposal does not fit (folder structure, no hardcoded presets) keeps generated code clean and maintainable.

### Change Log
- Created `.antigravity/.rules` and Obsidian documentation structure under `docs/` (`VoimaMyWorkouts.md`, `Idea.md`, `Architecture.md`, `Decisions.md`, `Dependencies.md`, `RoadMap.md`, `DevLog.md`).
- Logged **ADR-01 to ADR-07** in `Decisions.md` and drew initial Mermaid architecture + ER diagrams in `Architecture.md`.
- Initialized Flutter project (`com.jp.voima`) in `app/` with root `.gitignore` and `.gitattributes` (marking platform folders as vendored).
- **Step 01:** Built Scaled Layer-first skeleton, `.arb` localization (`en`/`fi`), Light/Dark `AppTheme`, 4-tab `AppShell`, `EmptyStateView`, and widget tests.
- **Step 02:** Implemented 6 pure Dart domain models, repository interfaces, `VoimaDatabase` (SQLite with `PRAGMA foreign_keys = ON` and indexes), `SqliteExerciseRepository`, `SqliteWorkoutRepository`, and in-memory SQLite unit tests (`sqflite_common_ffi`).
- **Step 03:** Wired `provider`, `ExerciseProvider`, `WorkoutFormatters`, `ConfirmDialog`, and built the **Exercises** tab (`ExercisesScreen`, `ExerciseFormSheet`, `GroupFormDialog`, `ExerciseDetailScreen`). Verified 12/12 tests passing.

### Next Steps
- Push initial repository to GitHub (`main`).
- Plan and build **Step 04** (Workout Templates tab + ordering).

---

## DATE 2026/12/19 (2,5h)

### Topics Studied
- Refined real-world gym UX before coding Step 04 & 05:
  - Workout templates ordered by creation order + drag-and-drop (`sort_order`), never forced alphabetical.
  - Exercises sorted by most frequently performed sessions first (`COUNT(DISTINCT session_id) DESC`) + compact **dropdown** group filter instead of a growing chip strip.
  - Upgraded exercise grouping to **many-to-many** (`exercise_group_links`) so one exercise can belong to multiple user groups (e.g., *Legs* + *Warm-up*).
  - Separated **Templates** (Tab 3, reusable programs) from **Workouts** (Tab 1: latest completed workout + scheduled workouts with `planned_for` + Free Workout) using a unified 3-state `workout_sessions` lifecycle (`Planned` → `Active` → `Completed`).
  - Active workout uses a **3-state focus layout**: collapsed completed exercises, expanded active exercise with **no set prefilling** (shows 2 side-by-side recent sessions: older on left, latest on right + template `min–max` rep range), and compact switchable upcoming exercises.
- Enforced strict design-system discipline from *multiplayer*: eliminated per-screen `Card` / border-radius / `InputDecoration` styling by extracting `AppCard`, `AppTextFormField`, `AppButton`, `GroupFilterDropdown`, and `ExerciseSessionCard`, plus 1–3 line file-header comments across `app/lib/`.
- Improved gym ergonomics during live testing: switched rest-time input/display from raw seconds to **minutes + seconds** (while keeping `rest_seconds` integer in SQLite), moved Active Workout bottom actions to `Scaffold.bottomNavigationBar` so the mobile keyboard stays cleanly above them, and added `TextInputAction.next` + `scrollPadding` for smooth field-to-field entry.
- Diagnosed a real SQLite migration bug during live testing: scheduling a workout failed on an existing v1 database because `ALTER TABLE ADD COLUMN` could not remove the legacy `started_at TEXT NOT NULL` constraint. Fixed with a v4 table-rebuild migration and added a dedicated v1 → v4 migration unit test.
- Learned why `testWidgets` (`FakeAsync`) should use lightweight in-memory fake repositories implementing `ExerciseRepository`/`WorkoutRepository` instead of `sqflite_common_ffi` isolates (which leave pending `txnSynchronized` timers), validating the Clean Architecture repository split.

### Change Log
- Logged **ADR-08 to ADR-13** in `Decisions.md`, updated `Architecture.md` (7-table ER diagram), `Idea.md`, `RoadMap.md`, and `.antigravity/.rules` (shared UI primitives + file headers).
- `app/lib/data/database/voima_database.dart`: Upgraded schema through v2 (`exercise_group_links`, `workout_templates.sort_order`, `workout_sessions.planned_for`), v3 (`template_exercises.target_reps_min`/`max`), and v4 (rebuilds legacy v1 `workout_sessions` so `started_at` is nullable).
- `app/lib/domain/` & `data/repositories/`: Updated `Exercise` (`groupIds`), `WorkoutTemplate` (`sortOrder`), `TemplateExercise` (`targetRepsMin`/`max`), `WorkoutSession` (`plannedFor`), added `ExerciseSessionHistory`, frequency-first exercise query, `reorderTemplates`, `getActiveSession`, and `getRecentSessionHistoryForExercise`.
- `app/lib/presentation/theme/app_theme.dart` & `widgets/common/`: Created `AppCard` (+ `AppCard.banner`), `AppTextFormField`, `AppButton`, `GroupFilterDropdown`, and `ExerciseSessionCard`; refactored all screens to use them with zero inline border styling.
- **Step 04:** Built `WorkoutProvider` and **Templates** tab (`TemplatesScreen`, `TemplateDetailScreen` read-only preview with Edit & extempore Start, `TemplateEditorScreen` with `x–y` rep ranges & drag-and-drop, `ExercisePickerSheet`).
- **Step 05:** Built `ActiveWorkoutProvider` (with automatic unfinished-session restore and past-only `started_at` validation), **Workouts** tab (`WorkoutsScreen`, `ScheduleWorkoutSheet`), and 3-state **Active Workout** screen (`ActiveWorkoutScreen`, `ActiveExerciseCard`).
- `app/lib/presentation/screens/exercises/exercise_detail_screen.dart`: Replaced "Latest" card with progress chart slot and added an independently scrollable 2-column grid of up to 8 `ExerciseSessionCard`s + "Show all" expandable sheet.
- `app/test/`: Added `workout_provider_test.dart`, `active_workout_provider_test.dart`, rest-duration formatter tests, and v1 → v4 DB migration test (**19/19 tests PASS**, 0 analyzer issues in app code).

### Next Steps
- Test the updated UI (left/right recent cards, keyboard flow, Exercise Detail history container) on device.
- **Step 06:** Build **History** tab (chronological list of completed workouts with date, time, name + session detail & past-only timestamp editing) → Gym field-test milestone!
---
## DATE 2026/12/20 (2h)

### Topics Studied
- **AI Coach options for a local-first app:** Evaluated 3 levels — (1) pure Dart rule-based progression (offline, 0 €), (2) optional Gemini API button reading SQLite history (0 € Free Tier, understands free-text set notes, can suggest next week's workouts), (3) on-device LLM (too heavy, 1–3 GB). Added **Step 11: Optional AI Coach (Gemini API)** to `RoadMap.md` so the offline core stays independent.
- **Shared layout refactor (`AppPageContainer`):** Spotted repeated page padding (`EdgeInsets.fromLTRB(16, ...)`) across all 7 screens. Extracted `AppPageContainer` (margins + optional `header` + `maxWidth: 640`) so spacing changes happen in one file and desktop layout (Step 10) works out of the box.
- **Per-set feedback notes (`maxLength = 120`):** Decided on per-set comments (`workout_sets.notes`) rather than adding a new `session_exercises` table — keeps DB and CSV flat, gives exact set context (*easy / grip slipped / max effort*) for both gym recall and future AI Coach.
- **Legacy Google Sheets vs. clean Voima CSV:** Audited real 2-year matrix spreadsheet (`Salikehitys - Treenit.csv`, ~90 workouts). Kept the app clean with a standard flat 1-row-per-set `Voima CSV` format (UTF-8 BOM for Finnish Excel, `,`/`;` delimiter detection, decimal commas, duplicate guard) and converted legacy data via a one-time script (`Salikehitys_voima_import.csv`).
- **Progress chart design (`fl_chart`):** Total reps per session distorted trends because warm-up sets inflated the bars. Switched to **top-set reps** (best reps at the session's `maxWeightKg`, naturally in the 3–15 range) + **last 10 sessions** default view + expandable horizontally scrollable full-history chart.
- **Backup & `.apk` upgrade safety:** Confirmed Android keeps `voima.db` intact when installing a new `.apk` over the old one (same package ID `com.jp.voima` + signing key + `_onUpgrade` migrations). Planned **Step 09** (Settings gear for EN/FI + Theme, Programs CSV, and optional 1-tap backup button).

### Lessons Learned
- **Flutter dialog controller lifecycle:** Never call `controller.dispose()` right after `await showDialog(...)` — the dialog's closing animation (~150 ms) is still rebuilding and crashes with `_dependents.isEmpty`. Always own `TextEditingController` inside a `StatefulWidget` dialog and dispose it in `State.dispose()`.
- **`sqflite_common_ffi` in-memory tests:** `inMemoryDatabasePath` reuses the same open DB connection unless `singleInstance: false` is set in `OpenDatabaseOptions`.
- **`file_picker` v13 breaking API change:** Uses static `FilePicker.pickFiles(...)` returning `List<PlatformFile>` directly (no `.platform`, no `.files`, no `.bytes`).
- **Modular payoff:** Adding per-set comments only required a 1-column DB v5 migration and a 5-line update in shared `ExerciseSessionCard`, which updated both Active Workout and Exercise Detail simultaneously.

### Fixes
- `app/lib/presentation/screens/workouts/active_exercise_card.dart`: Extracted `_SetCommentDialog` (`StatefulWidget`) to fix the `_dependents.isEmpty` red-screen crash when saving a set comment.
- `app/lib/data/database/voima_database.dart`: Added `singleInstance: false` to `openInMemory()` so multi-DB transfer unit tests stay isolated.
- `app/lib/domain/logic/exercise_chart_calculator.dart`: Switched chart bars from total reps to `topSetReps` so warm-up sets no longer distort progression trends.

### Change Log
- **Step 06 (`History`):** Built `HistoryScreen` (chronological list + live name search), `SessionDetailScreen` (read-only by default, mandatory `ConfirmDialog` warning before editing past workouts, past-only timestamp editing, per-set edit/add/delete via `EditSetDialog`), and extended `WorkoutProvider` + unit tests.
- **Layout refactor:** Created `AppPageContainer`, updated `.antigravity/.rules`, and removed manual outer page padding from all 7 screens.
- **Per-set comments (DB v5):** Added `workout_sets.notes`, `maxLength` on `AppTextFormField`, speech-bubble comment dialog on `ActiveExerciseCard`, and comment display in `ExerciseSessionCard` & `SessionDetailScreen`.
- **Step 08 (`CSV Transfer`):** Added `path_provider`, `share_plus`, `file_picker`; built pure Dart `VoimaCsvCodec`, `WorkoutTransferService`, `DataTransferSheet` (`AppShell` top bar `⇅`), and `workout_transfer_test.dart`. Converted `Salikehitys - Treenit.csv` → `Salikehitys_voima_import.csv` (**88 workouts, 31 exercises, 1,566 sets**).
- **Step 07 (`Charts`):** Added `fl_chart`, pure Dart `ExerciseChartCalculator` + unit tests, and dual-axis `ExerciseProgressChart` (last 10 sessions + expandable full scrollable chart) wired into `ExerciseDetailScreen`.
- Updated `RoadMap.md` (Steps 01–08 DONE; added Step 09 Settings/Programs CSV/1-tap backup, Step 10 Windows Desktop, Step 11 AI Coach) and `Dependencies.md`.
- Verified with `flutter analyze` (0 issues in app code) and `flutter test` (**26/26 PASS**).

### Next Steps
- Import `Salikehitys_voima_import.csv` on test phone, inspect real 2-year charts, and review the codebase in detail.
- **Step 09:** Settings modal (EN/FI language + theme), Workout Programs CSV import/export, and 1-tap backup option on workout finish.
---
# COPY FROM HERE, DO NOT FILL

## DATE YYYY/MM/DD (h)

### Topics Studied
- 
### Lessons Learned
- 
### Fixes
- 
### Change Log
- 
### PR
- 
### Next Steps
-
---

## 2026-12-19

### Topics
- Project kickoff and initial repository structure (`app/` + `docs/`).
- Reviewed architectural patterns from `pixel-painter` (Clean Architecture, `.arb` localization, ADR style, `AppShell`, `share_plus`) and `jobs` (`sqflite` + `sqflite_common_ffi`, `provider`, `fl_chart`).

### Change Log
- Created `.antigravity/.rules` for Voima.
- Created initial Obsidian documentation structure under `docs/`: `VoimaMyWorkouts.md`, `Idea.md`, `Decisions.md`, `Dependencies.md`, `DevLog.md`.
- Finalized core domain model (6 relational SQLite tables with user-defined exercise groups) and 4-tab navigation concept in `Idea.md`.
- Logged ADRs 01–07 in `Decisions.md` (Scaled Layer-first architecture, `sqflite`, `Provider`, `AppShell` 4-tab navigation, user-defined exercise groups).
- Initialized Flutter project (`com.jp.voima`) in `app/`.
- Completed Step 1: Scaled Layer-first folder skeleton, `.arb` localization (`en` + `fi`), Light/Dark `AppTheme`, 4-tab `AppShell`, placeholder screens, and widget tests.
- Completed Step 2: Pure Dart domain models (6 entities), repository interfaces, SQLite 6-table schema (`VoimaDatabase`) with foreign keys & indexes, SQLite repositories (`SqliteExerciseRepository`, `SqliteWorkoutRepository`), and in-memory SQLite unit tests (`sqflite_common_ffi`).
- Completed Step 3: Added `provider`, `ExerciseProvider`, `WorkoutFormatters`, shared `ConfirmDialog`, user-defined group filter/CRUD, `ExercisesScreen`, `ExerciseFormSheet` (with inline group creation), `ExerciseDetailScreen`, and unit/widget tests. Removed redundant `.gitkeep` files.
- Added `Architecture.md` (Mermaid layer & ER diagrams), `RoadMap.md` (Steps 01–08), root `.gitignore`, and `.gitattributes` for GitHub repository setup.

### Next Steps
- Step 4: Build **Build Workout** tab (create/edit planned workout templates) and **Workouts** tab (Free Workout + planned workout preview & active workout logger).

---

## 2026-12-20

### Topics
- Refined gym UX requirements: many-to-many exercise groups, compact dropdown filter, user-controlled drag ordering for templates and template exercises, frequency-first exercise sorting, and 3-state workout session lifecycle (`planned_for` / `started_at` / `finished_at`).

### Change Log
- Logged ADRs 08–12 in `Decisions.md` and updated `Architecture.md` (7-table ER diagram), `Idea.md`, and `RoadMap.md`.
- Upgraded `VoimaDatabase` to v2 (`exercise_group_links`, `workout_templates.sort_order`, `workout_sessions.planned_for`) and updated repositories with frequency-first exercise sorting.
- Created shared reusable widgets (`AppPrimaryButton`, `GroupFilterDropdown`) and updated Exercises tab for dropdown filtering and multi-group assignment.
- Built `WorkoutProvider` and **Templates** tab (`TemplatesScreen`, `TemplateEditorScreen`, `ExercisePickerSheet`) with drag-and-drop ordering.
- Expanded unit and widget test suite (`sqlite_repositories_test`, `exercise_provider_test`, `workout_provider_test`, `widget_test`).
- Refactored UI to shared reusable primitives (`AppCard`, `AppTextFormField`, `AppButton`) modeled on `multiplayer`, centralized input/card radii in `AppTheme`, and added 1–3 line English file headers across `app/lib/`.
- Switched exercise rest-time input/display to minutes and seconds via pure Dart `WorkoutFormatters` helpers.
- Completed Step 5: DB v3 (`target_reps_min`, `target_reps_max`), `ActiveWorkoutProvider` with automatic unfinished-session restore, **Workouts** tab (`WorkoutsScreen`, `ScheduleWorkoutSheet`), and 3-state **Active Workout** screen (`ActiveWorkoutScreen`, `ActiveExerciseCard` with 2 side-by-side recent-history cards, empty set inputs, past-only `startedAt` editing, and duration summary). Logged ADR 13.

### Next Steps
- Step 6: Build **History** tab (chronological list of completed workouts with date, time, name + full session detail & timestamp editing).
