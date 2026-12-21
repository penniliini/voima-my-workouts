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
   - List of planned workouts in **creation order**, freely **reorderable via drag-and-drop** (no forced alphabetical sort).
   - Preview a planned workout before starting or going back.
   - **Active workout (3-state focus layout):**
     - **Completed exercises:** Collapsed compact row (exercise name only; expandable if needed).
     - **Current exercise:** Expanded interactive card showing **latest performance** (last date, reps, weight kg), quick link to full exercise history, and editable sets (add/remove sets).
     - **Upcoming exercises:** Compact row showing **exercise name + set count** (helps estimate remaining time); tap any upcoming exercise to switch to it immediately or reorder mid-workout when equipment is busy.
2. **History:**
   - Chronological list showing date, time, and workout name.
   - Tap any entry to inspect the full recorded session.
3. **Build Workout:**
   - Create and edit planned workout templates from the exercise library (filterable by user-defined groups, sorted by most-performed first).
   - Drag-and-drop reordering of exercises inside the template + target set count per exercise.
4. **Exercises:**
   - User-defined exercise groups (e.g. Legs, Arms, Warm-up, Stretching) — no hardcoded preset groups; users create and manage their own groups.
   - Exercise library sorted by **most frequently performed first**, filterable by user-defined groups.
   - Exercise fields: name, group (`group_id`), rest timer (`rest_seconds`), and free-text notes.
   - Per-exercise detail view: latest performance summary, full timestamped history (reps & weights), and a combo progress chart (bars = reps, line = weight over time).

## 4. Relational Data Model (7 Tables)
1. `exercise_groups`: `id`, `name`, `created_at` (fully user-defined, no hardcoded defaults)
2. `exercises`: `id`, `name`, `rest_seconds`, `notes`, `created_at`
3. `exercise_group_links`: `exercise_id` (FK CASCADE), `group_id` (FK CASCADE) — many-to-many
4. `workout_templates`: `id`, `name`, `notes`, `sort_order`, `created_at`
5. `template_exercises`: `id`, `template_id`, `exercise_id`, `sort_order`, `target_sets`
6. `workout_sessions`: `id`, `template_id` (nullable FK for Free Workout), `name`, `planned_for` (nullable), `started_at` (nullable), `finished_at` (nullable), `notes`
7. `workout_sets`: `id`, `session_id`, `exercise_id`, `exercise_order`, `set_number`, `reps`, `weight_kg`, `performed_at`

## 5. Platform Scope & Data Portability
- **Primary target:** Mobile (Android / iOS), offline-first with local SQLite storage and zero backend/cloud infrastructure.
- **Planned desktop companion (Windows / Linux / macOS):** Reuse the exact same Flutter codebase on desktop via `sqflite_common_ffi` for convenient workout planning, larger-screen chart/history inspection, and preparing/importing spreadsheets.
- **Device-to-device sync without a server:** Export/import via open `.csv` / `.xlsx` files (portable backup and easy transfer between desktop and phone).
