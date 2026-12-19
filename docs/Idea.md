# Project Idea & Exploration: Voima

## 1. Goal
Build a personal, offline-first Flutter gym application with a clean, modular architecture that replaces a hard-to-sort workout spreadsheet:
- Visual, motivating overview of gym training without unnecessary bloat (no body-weight/body-measurement tracking for now).
- Handles variable set counts cleanly (e.g., 2 sets one day, 4 sets another).
- Imports existing workout data from Excel (`.xlsx`) or CSV (`.csv`).
- Exports and shares workout data as Excel or CSV for external viewing and backup.

## 2. Non-Negotiable Engineering Rules
- Separate `app/` (Flutter project) and `docs/` (Obsidian engineering notes).
- Scaled Layer-first Clean Architecture (`domain/`, `data/`, `presentation/`, `l10n/`).
- All code, identifiers, tests, and documentation in plain engineering English.
- Pure Dart domain layer and SQLite repositories covered by unit tests (`app/test/`).
- All UI strings centralized via `.arb` localization (no hardcoded strings).

## 3. Core Navigation & Screens (4 Main Tabs)
1. **Workouts (Planned & Active):**
   - **Free Workout** option first: start an ad-hoc workout and add exercises/sets as you go.
   - List of planned workouts (grouped/categorized, e.g., Legs, Upper, Arms).
   - Preview a planned workout before starting or going back.
   - During an active workout: add/remove exercises and sets freely, view each exercise's **latest performance** (date, sets, reps, weights), and open deeper exercise history on demand.
2. **History:**
   - Chronological list showing date, time, and workout name.
   - Tap any entry to inspect the full recorded session.
3. **Build Workout:**
   - Create and edit planned workout templates from the exercise library.
4. **Exercises:**
   - User-defined exercise groups (e.g. Legs, Arms, Back) — no hardcoded preset groups; users create and manage their own groups.
   - Exercise library: name, group (`group_id`), rest timer (`rest_seconds`), and free-text notes.
   - Per-exercise detail view: latest performance summary, full timestamped history (reps & weights), and a combo progress chart (bars = reps, line = weight over time).

## 4. Relational Data Model (6 Tables)
1. `exercise_groups`: `id`, `name`, `created_at` (fully user-defined, no hardcoded defaults)
2. `exercises`: `id`, `group_id` (nullable FK → `exercise_groups`, `ON DELETE SET NULL`), `name`, `rest_seconds`, `notes`, `created_at`
3. `workout_templates`: `id`, `name`, `notes`, `created_at`
4. `template_exercises`: `id`, `template_id`, `exercise_id`, `sort_order`, `target_sets`
5. `workout_sessions`: `id`, `template_id` (nullable FK for Free Workout), `name`, `started_at`, `finished_at`, `notes`
6. `workout_sets`: `id`, `session_id`, `exercise_id`, `exercise_order`, `set_number`, `reps`, `weight_kg`, `performed_at`
