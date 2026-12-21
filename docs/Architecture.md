# Voima — Architecture

## 1. Scaled Layer-First Clean Architecture

```mermaid
flowchart TD
    subgraph Presentation["Presentation Layer (Flutter UI)"]
        AppShell["AppShell (4 Tabs: Workouts, History, Templates, Exercises)"]
        Screens["Screens (workouts/, history/, templates/, exercises/)"]
        Widgets["Shared Widgets (common/, charts/)"]
        State["State (Provider: ExerciseProvider, WorkoutProvider)"]
        Theme["AppTheme (Light / Dark)"]
    end

    subgraph Domain["Domain Layer (Pure Dart — Unit Testable)"]
        Models["Models (6 Entities)"]
        RepoContracts["Repository Interfaces"]
        Logic["Pure Dart Logic (Formatters, Stats, Parsers)"]
    end

    subgraph Data["Data Layer (Persistence & File I/O)"]
        DB["VoimaDatabase (SQLite — 7 Tables)"]
        RepoImpl["SQLite Repositories"]
        Transfer["Excel (.xlsx) / CSV (.csv) + share_plus"]
    end

    L10n["l10n (.arb: EN / FI)"]

    AppShell --> Screens
    Screens --> Widgets
    Screens --> State
    Screens --> L10n
    State --> RepoContracts
    State --> Logic
    RepoImpl -. implements .-> RepoContracts
    RepoImpl --> DB
    Transfer --> Logic
    Transfer --> RepoContracts
```

## 2. Relational Database Schema (SQLite — 7 Tables)

```mermaid
erDiagram
    EXERCISE_GROUPS ||--o{ EXERCISE_GROUP_LINKS : "linked via (ON DELETE CASCADE)"
    EXERCISES ||--o{ EXERCISE_GROUP_LINKS : "belongs to many (ON DELETE CASCADE)"
    WORKOUT_TEMPLATES ||--o{ TEMPLATE_EXERCISES : "contains (ON DELETE CASCADE)"
    EXERCISES ||--o{ TEMPLATE_EXERCISES : "referenced by"
    WORKOUT_TEMPLATES ||--o{ WORKOUT_SESSIONS : "starts from (nullable / Free Workout)"
    WORKOUT_SESSIONS ||--o{ WORKOUT_SETS : "records (ON DELETE CASCADE)"
    EXERCISES ||--o{ WORKOUT_SETS : "performed in"

    EXERCISE_GROUPS {
        int id PK
        string name UK
        string created_at
    }

    EXERCISES {
        int id PK
        string name
        int rest_seconds "nullable"
        string notes
        string created_at
    }

    EXERCISE_GROUP_LINKS {
        int exercise_id PK,FK
        int group_id PK,FK
    }

    WORKOUT_TEMPLATES {
        int id PK
        string name
        string notes
        int sort_order
        string created_at
    }

    TEMPLATE_EXERCISES {
        int id PK
        int template_id FK
        int exercise_id FK
        int sort_order
        int target_sets
    }

    WORKOUT_SESSIONS {
        int id PK
        int template_id FK "nullable (Free Workout)"
        string name
        string planned_for "nullable (Scheduled)"
        string started_at "nullable (Active)"
        string finished_at "nullable (Completed)"
        string notes
    }

    WORKOUT_SETS {
        int id PK
        int session_id FK
        int exercise_id FK
        int exercise_order
        int set_number
        int reps
        double weight_kg
        string performed_at
    }
```

## 3. Folder Structure (`app/lib/`)

```text
app/lib/
├── domain/
│   ├── models/          # Immutable pure Dart entities
│   ├── repositories/    # Abstract data contracts
│   └── logic/           # Formatters, chart series, import/export parsers
├── data/
│   ├── database/        # SQLite schema, foreign keys, indexes
│   ├── repositories/    # sqflite implementations
│   └── transfer/        # Excel/CSV file I/O and OS share sheet
├── presentation/
│   ├── theme/           # Material 3 Light & Dark themes
│   ├── state/           # Provider ChangeNotifiers
│   ├── widgets/
│   │   ├── common/      # AppPrimaryButton, GroupFilterDropdown, ConfirmDialog, EmptyStateView
│   │   └── charts/      # Dual-axis reps/weight progress chart
│   └── screens/
│       ├── app_shell.dart
│       ├── workouts/    # Latest workout, scheduled workouts, Free Workout, Active workout
│       ├── history/     # Completed sessions list & session detail
│       ├── templates/   # Workout programs list (reorderable) & template editor
│       └── exercises/   # Exercise library (dropdown filter), multi-group form, detail
└── l10n/                # app_en.arb, app_fi.arb
```
