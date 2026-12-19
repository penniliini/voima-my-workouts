# Voima — Architecture

## 1. Scaled Layer-First Clean Architecture

```mermaid
flowchart TD
    subgraph Presentation["Presentation Layer (Flutter UI)"]
        AppShell["AppShell (4 Tabs)"]
        Screens["Screens: Workouts, History, Build, Exercises"]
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
        DB["VoimaDatabase (SQLite / sqflite)"]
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

## 2. Relational Database Schema (SQLite — 6 Tables)

```mermaid
erDiagram
    EXERCISE_GROUPS ||--o{ EXERCISES : "categorizes (ON DELETE SET NULL)"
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
        int group_id FK "nullable"
        string name
        int rest_seconds "nullable"
        string notes
        string created_at
    }

    WORKOUT_TEMPLATES {
        int id PK
        string name
        string notes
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
        string started_at
        string finished_at "nullable (Active)"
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
│   │   ├── common/      # Shared dialogs, empty states, buttons
│   │   └── charts/      # Dual-axis reps/weight progress chart
│   └── screens/
│       ├── app_shell.dart
│       ├── workouts/    # Planned workouts, Free Workout, Active workout
│       ├── history/     # Completed sessions list & session detail
│       ├── builder/     # Create & edit workout templates
│       └── exercises/   # Groups, exercise library, exercise detail
└── l10n/                # app_en.arb, app_fi.arb
```
