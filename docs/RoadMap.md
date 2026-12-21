# Voima — Project Roadmap

Living step-by-step plan. Ordered so an early working version can be tested directly at the gym before building Excel/CSV import and export.

---

### Step 01: Architecture Skeleton, Localization & `AppShell`
**Status:** DONE (2026-12-19)  
**Focus:** Scaled Layer-first folder layout, `.arb` localization (EN/FI), Material 3 Light/Dark `AppTheme`, 4-tab `AppShell`, and widget tests.

---

### Step 02: Domain Models & SQLite Persistence
**Status:** DONE (2026-12-19)  
**Focus:** 6 pure Dart domain models, repository interfaces, normalized SQLite schema (`VoimaDatabase`), SQLite repositories, and in-memory unit tests (`sqflite_common_ffi`).

---

### Step 03: State Management (`Provider`) & Exercises Tab
**Status:** DONE (2026-12-19)  
**Focus:** `ExerciseProvider`, user-defined exercise groups (filter, create, rename, delete), exercise CRUD with inline group creation, `ExerciseDetailScreen`, and unit/widget tests.

---

### Step 04: Workout Templates Tab & Multi-Group Exercises
**Status:** DONE (2026-12-20)  
**Focus:**
- DB v2 schema: `exercise_group_links` (many-to-many), `workout_templates.sort_order`, `workout_sessions.planned_for`, and frequency-first exercise sorting (`COUNT(DISTINCT session_id) DESC`).
- Shared reusable UI components (`AppPrimaryButton`, `GroupFilterDropdown`).
- Updated Exercises tab with dropdown group filter and multi-group selection.
- `WorkoutProvider` + **Templates** tab: top "+ Add new program" button, drag-reorderable template list, template editor with exercise picker & drag-and-drop exercise ordering.

---

### Step 05: Workouts Tab & Active Gym Session Logger
**Status:** DONE (2026-12-20)  
**Focus:**
- DB v3 migration adding `target_reps_min` and `target_reps_max` to `template_exercises` + `getRecentSessionHistoryForExercise(limit: 2)`.
- **Workouts tab:** Active workout resume banner, latest completed workout summary, Free Workout trigger, Schedule Workout sheet (`planned_for`), and planned workouts list.
- **3-state Active Workout screen:** collapsed completed exercises, expanded active exercise (2 side-by-side recent-history cards, planned rep range, empty editable set rows, add/remove sets, history link), compact switchable upcoming exercises, past-only `started_at` editing, finish summary with total duration in minutes, and automatic unfinished-session restore.

---

### Step 06: History Tab & Session Detail
**Status:** DONE (2026-12-21)  
**Focus:**
- Chronological list of completed workouts (name, date, start time, duration in minutes) with live search filter (`AppTextFormField`).
- `SessionDetailScreen` (read-only by default) with mandatory confirmation dialog before editing past workouts (`ConfirmDialog`), past-only timestamp editing, per-set edit/add/delete (`EditSetDialog`), exercise-detail deep links, and session deletion.

*(Gym field-test milestone reached: all 4 core tabs are live and usable at the gym!)*

---

### Step 07: Exercise Progress Chart (Bars = Reps, Line = Weight)
**Status:** DONE (2026-12-21)  
**Focus:**
- Pure Dart `ExerciseChartCalculator` (`domain/logic/`) computing chronological total reps, max weight (kg), and rounded Y-axis bounds with unit tests.
- Reusable `ExerciseProgressChart` (`presentation/widgets/charts/`) using `fl_chart` layered `BarChart` + `LineChart` wired into `ExerciseDetailScreen`.

---

### Step 08: Excel (`.xlsx`) & CSV (`.csv`) Export & Import
**Status:** DONE (2026-12-21)  
**Focus:**
- Pure Dart RFC-4180 `VoimaCsvCodec` (UTF-8 BOM for Finnish Excel, `,`/`;` delimiter detection, decimal commas, `DD.MM.YYYY` & `YYYY-MM-DD` dates).
- `WorkoutTransferService`: lossless CSV export (`share_plus` + `path_provider`) and validated CSV import (`file_picker`, auto-creating missing groups/exercises, duplicate session protection).
- Top-bar `DataTransferSheet` accessible from `AppShell` + unit tests + one-time conversion of legacy `Salikehitys - Treenit.csv` into clean `Salikehitys_voima_import.csv`.

---

### Step 09: Settings, Programs CSV & 1-Tap Backup
**Status:** PENDING  
**Focus:**
- Settings modal (gear icon in `AppBar`): language selector (`EN` / `FI`) and theme selector (`System` / `Light` / `Dark`), persisted via `shared_preferences`.
- Workout Templates (Programs) CSV export & auto-detected import (same `⇅` menu) so programs, groups, exercises, and history transfer 100% between test phone and daily phone.
- 1-tap **"Share / Save CSV backup"** button directly inside the Workout Completed summary dialog (Option 1B).

---

### Step 10: Desktop Support (Windows Companion)
**Status:** PENDING  
**Focus:** Enable native Windows desktop runtime (`sqflite_common_ffi` initialization on desktop + responsive layout checks) so workout plans and history can be managed on a larger screen and transferred to mobile via CSV/Excel without a backend.

---

### Step 11: Optional AI Coach (Gemini API)
**Status:** PENDING  
**Focus:** Optional online coaching module using the user's Gemini API key (offline core stays untouched): analyzes recent SQLite workout history and notes, highlights progression trends and weight-increase tips, and can suggest next week's scheduled workouts for user approval.
