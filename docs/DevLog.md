# Development Log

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
