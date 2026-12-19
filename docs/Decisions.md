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
