# Architectural Decisions (ADR)

## ADR Rules
- Use a running number and short title.
- Keep entries concise (KISS):
  - **Options:**
  - **Decision:**
  - **Why:**
  - **Impact:**

---

### 01: Separate `app/` and `docs/` Root Layout
- **Options:** Flutter project directly in repository root vs. separate `app/` and `docs/` directories.
- **Decision:** Place the Flutter project in `app/` and Obsidian engineering documentation in `docs/`.
- **Why:** Keeps Flutter platform folders and generated files separated from project notes and documentation, matching the structure used in `pixel-painter`.
- **Impact:** Clean repository root; Obsidian notes remain organized under `docs/` without mixing with build artifacts.

---

### 02: Centralized Localization (`.arb`)
- **Options:** Hardcoded UI strings in widgets vs. centralized `.arb` localization from the start.
- **Decision:** Use Flutter `flutter_localizations` + `.arb` files in `app/lib/l10n/` for all user-facing text.
- **Why:** Prevents hardcoded strings from spreading into widgets, keeps UI code clean, and allows adding Finnish/English easily.
- **Impact:** Every label, button, error message, and dialog is referenced through generated localization keys.

---

### 03: Scaled Layer-First Clean Architecture
- **Options:** Flat Layer-first vs. Scaled (Grouped) Layer-first vs. Feature-first (`core/` + `features/`).
- **Decision:** Use Scaled Layer-first (`domain/`, `data/`, `presentation/`, `l10n/`) with grouped subfolders inside `presentation/` (`theme/`, `state/`, `widgets/common/`, `widgets/charts/`, `screens/<tab>/`).
- **Why:** Industry-standard Clean Architecture that keeps shared UI components (buttons, cards, dialogs) in one obvious place while organizing screens cleanly by the 4 main tabs.
- **Impact:** Pure Dart logic stays isolated in `domain/` for fast unit testing, and shared widgets stay consistent across all screens.

---

### 04: Local Persistence with SQLite (`sqflite`)
- **Options:** JSON files vs. Drift vs. SQLite (`sqflite` + `sqflite_common_ffi`).
- **Decision:** Use `sqflite` for on-device relational storage and `sqflite_common_ffi` for unit testing database queries.
- **Why:** Gym data is naturally relational (exercises, templates, sessions, variable-length sets). SQLite handles variable set counts cleanly, makes latest-performance and chart-history queries fast, requires no code generation, and is already proven in `jobs`.
- **Impact:** Offline-first storage with a normalized 5-table schema and unit-testable SQL repositories.

---

### 05: State Management with `Provider`
- **Options:** Plain Flutter `ChangeNotifier`/`ValueNotifier` vs. `Provider` vs. Riverpod.
- **Decision:** Use `Provider` (`ChangeNotifierProvider`) to connect repositories and domain logic to the presentation layer.
- **Why:** Lightweight, explicit, easy to unit test, and already familiar from the `jobs` project.
- **Impact:** Predictable state updates across tabs without introducing heavy boilerplate.

---

### 06: Four-Tab Navigation via Shared `AppShell`
- **Options:** Separate `Scaffold` per screen vs. single shared `AppShell` with Material 3 `NavigationBar`.
- **Decision:** Use a shared `AppShell` hosting 4 main tabs: `Workouts` (planned + free workout), `History`, `Build`, and `Exercises`.
- **Why:** Keeps navigation, theming, and tab-specific `AppBar` actions consistent across the app (proven in `pixel-painter`).
- **Impact:** Single entry point for navigation and easy access to all core workflows.

---

### 07: User-Defined Exercise Groups (No Hardcoded Presets)
- **Options:** Hardcoded muscle-group enum in code vs. plain text column on `exercises` vs. dedicated user-managed `exercise_groups` table.
- **Decision:** Store user-created groups in a dedicated `exercise_groups` table referenced by nullable `group_id` (`ON DELETE SET NULL`) on `exercises`, with zero hardcoded preset groups.
- **Why:** Gives the user full control over their own grouping without forcing fixed categories, prevents duplicate typos (e.g., "Legs" vs. "legs "), makes renaming groups instant, and preserves exercises and workout history even if a group is deleted.
- **Impact:** Clean normalized schema (6 tables); UI provides group creation/selection dynamically from the database.

---

### 08: User-Controlled Drag Ordering for Workout Templates
- **Options:** Alphabetical sort vs. category-grouped list vs. creation order with drag-and-drop (`sort_order`).
- **Decision:** Store an explicit `sort_order` on `workout_templates` (defaulting to creation order) and allow drag-and-drop reordering in the UI.
- **Why:** Users organize training splits according to personal preference (e.g. weekly rotation), not alphabetical order.
- **Impact:** Adds `sort_order` column to `workout_templates` (DB v2 migration) and `ReorderableListView` in the UI.

---

### 09: Frequency-First Exercise Sorting + Group Filtering
- **Options:** Alphabetical list only vs. manual favorites vs. most-performed-first (`COUNT(DISTINCT session_id) DESC`) with user-group filters.
- **Decision:** Sort exercises by most frequently performed sessions first (tie-broken alphabetically) while keeping user-defined group filter chips in both the Exercises tab and Workout Builder picker.
- **Why:** Surfaces the most relevant exercises automatically without manual pinning, while group filters make building targeted workouts (Legs, Arms, Warm-up, Stretching) fast.
- **Impact:** Single SQL `LEFT JOIN` query in `SqliteExerciseRepository`; zero extra user maintenance.

---

### 10: Three-State Focus Layout for Active Workouts
- **Options:** All exercises expanded at once vs. single-exercise wizard (locked order) vs. 3-state collapsible list (completed compact / current expanded / upcoming compact with set count) with mid-workout switching.
- **Decision:** Use the 3-state focus list where completed exercises collapse to name only, the current exercise expands with latest-performance history and set inputs, and upcoming exercises show name + set count and can be tapped or reordered anytime.
- **Why:** Keeps the phone screen uncluttered at the gym, shows remaining workload at a glance, and handles busy gym equipment smoothly by letting the user switch exercise order on the fly.
- **Impact:** Fast one-handed gym UX without locking the user into a rigid sequence.

---

### 11: Many-to-Many Exercise Groups (`exercise_group_links`) & Dropdown Filter
- **Options:** Single `group_id` per exercise + horizontal chip strip vs. many-to-many junction table `exercise_group_links` + shared `GroupFilterDropdown`.
- **Decision:** Allow each exercise to belong to multiple user-defined groups via `exercise_group_links(exercise_id, group_id)` and filter lists using a shared `GroupFilterDropdown` widget. Group creation lives inside the exercise form.
- **Why:** Exercises often span multiple user categories (e.g., Legs + Warm-up), and a dropdown stays compact even when a user defines 15+ groups. Deleting a group only deletes link rows, never exercises or workout history.
- **Impact:** 7-table relational schema; `GroupFilterDropdown` is reused across both `ExercisesScreen` and `ExercisePickerSheet`.

---

### 12: Three-State Workout Session Lifecycle (`planned_for`, `started_at`, `finished_at`)
- **Options:** Separate `scheduled_workouts` table vs. unified `workout_sessions` table with nullable `planned_for`, `started_at`, and `finished_at`.
- **Decision:** Use a single `workout_sessions` table representing Planned (`planned_for != null, started_at == null`), Active (`started_at != null, finished_at == null`), and Completed (`finished_at != null`) states. Timestamps can be edited into the past (`<= now`), never into the future.
- **Why:** Keeps templates strictly reusable in `workout_templates` while letting users schedule upcoming workouts on the Workouts tab and transition them seamlessly into active and completed sessions without duplicating data.
- **Impact:** Clean separation between **Templates** (Tab 3) and **Workouts** (Tab 1: latest completed workout + scheduled workouts + Free Workout).

---

### 13: Empty Set Inputs with Side-by-Side 2-Session History & Template Rep Ranges
- **Options:** Auto-prefilling current sets from previous session vs. empty set inputs alongside two side-by-side recent-history cards and optional `min–max` target rep ranges.
- **Decision:** Keep active workout set inputs empty (no auto-prefill), auto-generate the planned number of empty set rows from the template, show optional `x–y` target rep ranges, and display up to 2 recent completed sessions side by side under the active exercise name. Defer rest countdown timer for later design.
- **Why:** Training intensity varies (heavy singles vs. volume work), so prefilled numbers risk accidental wrong entries; seeing the last 2 sessions side by side gives full context while keeping input intentional.
- **Impact:** DB v3 adds `target_reps_min` and `target_reps_max` to `template_exercises`; `ActiveWorkoutProvider` persists sets immediately and computes total duration in minutes on finish.
