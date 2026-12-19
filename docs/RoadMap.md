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

### Step 04: Workout Builder Tab (Planned Workouts)
**Status:** PENDING  
**Focus:** `WorkoutProvider` + Build Workout tab to create, edit, reorder, and delete planned workout templates using exercises from the library.

---

### Step 05: Workouts Tab & Active Gym Session Logger
**Status:** PENDING  
**Focus:**
- Planned workouts list (preview before starting) + **Free Workout** as the first option.
- Active workout screen: add/remove exercises and sets dynamically, display each exercise's latest performance inline, open exercise history mid-workout, optional rest timer, and persist active session so data survives app restarts.

---

### Step 06: History Tab & Session Detail
**Status:** PENDING  
**Focus:** Chronological list of completed workouts (date, time, workout name), session detail view, and ability to edit or delete past sessions.

*(Gym field-test milestone: usable on-device at the gym to validate UX and refine UI before adding charts and file transfer.)*

---

### Step 07: Exercise Progress Chart (Bars = Reps, Line = Weight)
**Status:** PENDING  
**Focus:** Pure Dart chart-series aggregator (with unit tests) and dual-axis combo chart (`fl_chart`) inside `ExerciseDetailScreen`.

---

### Step 08: Excel (`.xlsx`) & CSV (`.csv`) Export & Import
**Status:** PENDING  
**Focus:**
- Export workout history to `.csv` and `.xlsx` and share via native OS share sheet (`share_plus`).
- Import existing spreadsheet data with validation (decimal separators, dates, auto-creating missing groups/exercises, duplicate protection) and unit tests.
