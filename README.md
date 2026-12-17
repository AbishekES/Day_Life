# DayLife — Plan Your Day. Live Your Life.

> **Offline-first personal daily-life management app** built with Flutter & Dart (Android first).
> Not just a to-do list — a complete system for planning, executing, and tracking your entire day.

---

## 📖 Table of Contents

1. [Project Vision & Core Pillars](#1-project-vision--core-pillars)
2. [UI Design Direction](#2-ui-design-direction-dark-mode-first)
3. [Complete A–Z Functions & Critical Behavior](#3-complete-a-z-functions--critical-behavior)
4. [Architecture & Folder Structure](#4-architecture--folder-structure)
5. [Tech Stack & Dependencies](#5-tech-stack--dependencies)
6. [Development Priorities & Roadmap](#6-development-priorities--roadmap)
7. [Critical Alarm/Offline Requirements](#7-critical-alarmoffline-requirements)
8. [Getting Started](#8-getting-started)
9. [Testing Strategy](#9-testing-strategy)
10. [Contributing](#10-contributing)

---

## 1. Project Vision & Core Pillars

DayLife helps users organize their entire day across **three pillars**:

| Pillar | Description |
|--------|-------------|
| **Planning** | Wake-up alarms, routines (Morning, Night, Study, Workout, Custom), daily schedule timeline, calendar views (Daily, Weekly, Monthly), and `DayTask` management. |
| **Execution** | Advance reminders, task-specific alarms, rock-solid background/reboot/timezone handling. |
| **Tracking** | Task statuses (`Upcoming`, `In Progress`, `Completed`, `Missed`, `Skipped`), Reminder Center, daily/weekly/monthly progress statistics. |

---

## 2. UI Design Direction (Dark Mode First)

- **Deep dark background** with crisp dark surfaces and vibrant status accents:
  - **Cyan** — active/in-progress
  - **Warm Amber/Orange** — upcoming/pending
  - **Soft Green** — completed/success
  - **Red/Pink** — missed/overdue
  - **Gray** — skipped/disabled
- Modern, clean, minimal yet rich layouts — avoiding cluttered or generic to-do app designs.
- Support for **Light & Dark themes**, smooth transitions, reusable widgets, responsive layouts.
- **Key visual patterns:**
  - Top date selector strip
  - Vertical daily timeline with current-time indicator
  - Routine progress cards
  - Status badges
  - Clean statistics breakdowns

---

## 3. Complete A–Z Functions & Critical Behavior

### 3.1 Task & Schedule Management
- Create, edit, delete, reschedule tasks
- Fields: title, description, start time, end time, date, priority, recurring rules
- Advance reminders (configurable: 5/10/15/30/60 min before)
- Task-specific alarms (separate from reminders)
- Daily timeline view with visual time-blocks

### 3.2 Task Statuses
| Status | Description |
|--------|-------------|
| `Upcoming` | Scheduled, not yet started |
| `In Progress` | Currently within time window |
| `Completed` | User marked done |
| `Missed` | Time passed without completion |
| `Skipped` | User intentionally skipped |

### 3.3 Smart Reminder & Alarm Engine (Local-First) ⚡ **CRITICAL**
| Requirement | Behavior |
|-------------|----------|
| **Offline-first** | Core scheduling, reminders, alarms run locally — no internet/Firebase required |
| **Background & reboot** | Alarms/notifications work when app is closed; recover after device reboot |
| **Granular cancellation** | Marking a task **Completed** cancels **only that task's** pending reminders/alarms — never others |
| **Reschedule safety** | Rescheduling updates schedule without duplicate alarms |
| **Delete cleanup** | Deleting a task cancels its pending reminders/alarms |
| **Permission handling** | Notification permission, Android exact alarm permission, battery optimization |
| **Timezone/date changes** | Handle gracefully without missed/duplicate triggers |
| **Recurring tasks** | Generate instances without duplicates |

### 3.4 Routines, Calendar, Reminder Center & Stats
- **Routines:** Morning, Night, Study, Workout, Custom (user-defined)
- **Calendar:** Daily, Weekly, Monthly views
- **Reminder Center:** Upcoming, Important, Missed, Completed history
- **Statistics:** Daily/weekly/monthly productivity, routine consistency

### 3.5 Storage & Cloud (Optional)
- **Local:** Hive or SQLite for offline-first persistence
- **Notifications:** flutter_local_notifications + Android AlarmManager
- **Cloud (optional):** Firebase Auth + Firestore only for account management & cloud sync/backup

---

## 4. Architecture & Folder Structure

```
day_life/
├── android/                    # Android native config (permissions, AlarmManager, boot receiver)
├── ios/                        # iOS native config (future)
├── lib/
│   ├── main.dart               # App entry, theme, routing init
│   ├── app/
│   │   ├── router.dart         # GoRouter configuration (16 screens)
│   │   ├── theme/
│   │   │   ├── app_colors.dart      # Dark/light color tokens
│   │   │   ├── app_theme.dart       # ThemeData builders
│   │   │   └── app_text_styles.dart # Typography scale
│   │   └── constants/
│   │       ├── app_constants.dart   # Keys, enums, defaults
│   │       └── route_names.dart     # Route name constants
│   ├── core/
│   │   ├── di/                 # Dependency injection (get_it / riverpod)
│   │   ├── services/
│   │   │   ├── alarm_service.dart        # AlarmManager wrapper (exact alarms, reboot)
│   │   │   ├── notification_service.dart # Local notifications (channels, scheduling)
│   │   │   ├── storage_service.dart      # Hive/SQLite abstraction
│   │   │   ├── timezone_service.dart     # Timezone/date change listeners
│   │   │   └── permission_service.dart   # Runtime permissions (notif, exact alarm, battery)
│   │   ├── utils/
│   │   │   ├── date_time_utils.dart
│   │   │   ├── id_generator.dart         # Unique IDs for tasks/alarms
│   │   │   └── validators.dart
│   │   └── exceptions/
│   │       └── app_exceptions.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── day_task.dart             # Core task model
│   │   │   ├── routine.dart              # Routine model
│   │   │   ├── reminder.dart             # Reminder model
│   │   │   ├── alarm.dart                # Alarm model
│   │   │   ├── task_status.dart          # Enum: Upcoming, InProgress, Completed, Missed, Skipped
│   │   │   ├── priority.dart             # Enum: Low, Medium, High, Critical
│   │   │   ├── recurrence_rule.dart      # Daily, Weekly, Monthly, Custom
│   │   │   └── statistics.dart           # Stats aggregates
│   │   ├── repositories/
│   │   │   ├── task_repository.dart
│   │   │   ├── routine_repository.dart
│   │   │   ├── reminder_repository.dart
│   │   │   └── alarm_repository.dart
│   │   ├── datasources/
│   │   │   ├── local/
│   │   │   │   ├── hive_boxes.dart
│   │   │   │   ├── task_local_datasource.dart
│   │   │   │   └── ...
│   │   │   └── remote/                   # Firebase (optional, future)
│   │   └── mappers/                      # DTO <-> Domain mappers
│   ├── domain/
│   │   ├── usecases/
│   │   │   ├── task/
│   │   │   │   ├── create_task.dart
│   │   │   │   ├── update_task.dart
│   │   │   │   ├── delete_task.dart
│   │   │   │   ├── reschedule_task.dart
│   │   │   │   ├── complete_task.dart      # Cancels only this task's alarms
│   │   │   │   ├── skip_task.dart
│   │   │   │   └── get_tasks_by_date.dart
│   │   │   ├── routine/
│   │   │   │   ├── create_routine.dart
│   │   │   │   ├── update_routine.dart
│   │   │   │   └── get_routines_by_type.dart
│   │   │   ├── reminder/
│   │   │   │   ├── schedule_reminder.dart
│   │   │   │   ├── cancel_reminder.dart
│   │   │   │   └── get_upcoming_reminders.dart
│   │   │   ├── alarm/
│   │   │   │   ├── schedule_alarm.dart
│   │   │   │   ├── cancel_alarm.dart
│   │   │   │   └── reschedule_alarm.dart
│   │   │   ├── statistics/
│   │   │   │   ├── get_daily_stats.dart
│   │   │   │   ├── get_weekly_stats.dart
│   │   │   │   └── get_monthly_stats.dart
│   │   │   └── sync/
│   │   │       ├── backup_to_cloud.dart
│   │   │       └── restore_from_cloud.dart
│   │   └── entities/                     # Pure domain entities (no framework deps)
│   ├── presentation/
│   │   ├── screens/                      # 16 Screens (see Section 6)
│   │   │   ├── splash/
│   │   │   ├── onboarding/
│   │   │   ├── auth/
│   │   │   │   ├── login_screen.dart
│   │   │   │   └── register_screen.dart
│   │   │   ├── home/
│   │   │   │   └── home_dashboard_screen.dart
│   │   │   ├── schedule/
│   │   │   │   ├── daily_schedule_screen.dart
│   │   │   │   ├── add_task_screen.dart
│   │   │   │   └── task_details_screen.dart
│   │   │   ├── routines/
│   │   │   │   └── routine_manager_screen.dart
│   │   │   ├── calendar/
│   │   │   │   └── calendar_screen.dart    # Daily/Weekly/Monthly tabs
│   │   │   ├── reminders/
│   │   │   │   ├── reminder_center_screen.dart
│   │   │   │   ├── reminder_settings_screen.dart
│   │   │   │   └── alarm_settings_screen.dart
│   │   │   ├── statistics/
│   │   │   │   └── statistics_screen.dart
│   │   │   ├── profile/
│   │   │   │   └── profile_screen.dart
│   │   │   └── settings/
│   │   │       └── app_settings_screen.dart
│   │   ├── widgets/
│   │   │   ├── common/
│   │   │   │   ├── app_button.dart
│   │   │   │   ├── app_text_field.dart
│   │   │   │   ├── status_badge.dart
│   │   │   │   ├── priority_indicator.dart
│   │   │   │   └── loading_indicator.dart
│   │   │   ├── timeline/
│   │   │   │   ├── daily_timeline.dart
│   │   │   │   ├── timeline_event.dart
│   │   │   │   ├── current_time_indicator.dart
│   │   │   │   └── time_block.dart
│   │   │   ├── routine/
│   │   │   │   ├── routine_card.dart
│   │   │   │   ├── routine_progress_ring.dart
│   │   │   │   └── routine_task_tile.dart
│   │   │   ├── calendar/
│   │   │   │   ├── calendar_header.dart
│   │   │   │   ├── day_cell.dart
│   │   │   │   ├── week_view.dart
│   │   │   │   └── month_view.dart
│   │   │   ├── reminders/
│   │   │   │   ├── reminder_list.dart
│   │   │   │   ├── reminder_filter_chips.dart
│   │   │   │   └── reminder_empty_state.dart
│   │   │   └── stats/
│   │   │       ├── stat_card.dart
│   │   │       ├── progress_chart.dart
│   │   │       └── routine_consistency_chart.dart
│   │   ├── providers/                    # Riverpod providers / state notifiers
│   │   │   ├── task_provider.dart
│   │   │   ├── routine_provider.dart
│   │   │   ├── reminder_provider.dart
│   │   │   ├── alarm_provider.dart
│   │   │   ├── theme_provider.dart
│   │   │   ├── auth_provider.dart
│   │   │   └── statistics_provider.dart
│   │   └── themes/
│   │       └── app_theme_extension.dart  # Custom theme extensions for status colors
│   └── l10n/                             # Localization (future)
├── test/
│   ├── unit/
│   │   ├── domain/
│   │   ├── data/
│   │   └── core/
│   ├── widget/
│   └── integration/
├── integration_test/
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

### Architectural Principles
- **Clean Architecture** — Domain (pure Dart) → Data → Presentation layers
- **Repository Pattern** — Abstract data sources behind repositories
- **Use Case Driven** — Each user action = a use case (single responsibility)
- **Dependency Injection** — `get_it` + `flutter_riverpod` for service locator & state
- **Offline-First** — Local DB is source of truth; cloud is optional sync layer
- **Reactive UI** — Riverpod `StateNotifier` / `AsyncValue` for loading/error/data states

---

## 5. Tech Stack & Dependencies

| Category | Package | Purpose |
|----------|---------|---------|
| **State Management** | `flutter_riverpod` | Reactive, compile-safe DI & state |
| **Routing** | `go_router` | Declarative, deep-link ready navigation |
| **Local DB** | `hive` + `hive_flutter` | Fast, offline-first key-value / object storage |
| **Local Notifications** | `flutter_local_notifications` | Cross-platform notification scheduling |
| **Android Alarms** | `android_alarm_manager` + `permission_handler` | Exact alarms, boot receiver, permission handling |
| **Timezone** | `timezone` + `flutter_native_timezone` | TZ database, date change handling |
| **Date/Time** | `intl` | Formatting, parsing, locale |
| **Charts** | `fl_chart` | Statistics visualizations |
| **DI** | `get_it` | Service locator for core services |
| **Utilities** | `uuid`, `equatable`, `collection` | IDs, value equality, helpers |
| **Testing** | `flutter_test`, `mockito`, `integration_test` | Unit, widget, integration tests |
| **Linting** | `very_good_analysis` | Strict static analysis |
| **Cloud (Optional)** | `firebase_auth`, `cloud_firestore` | Auth & sync (Phase 7+) |

---

## 6. Development Priorities & Roadmap

| Phase | Focus | Screens / Features |
|-------|-------|-------------------|
| **1** | **UI & Navigation** | Splash, Onboarding, Login, Register, Home Dashboard, App Settings — theme, routing, reusable widgets |
| **2** | **Task Management Logic** | Add Task, Task Details, Daily Schedule — CRUD, validation, status transitions |
| **3** | **Daily Schedule & Calendar** | Daily Schedule (timeline), Calendar (Daily/Weekly/Monthly), date selector strip |
| **4** | **Reminder & Alarm Engine** | Reminder Center, Reminder Settings, Alarm Settings — **core offline alarm logic**, reboot, timezone, permissions |
| **5** | **Routine Management** | Routine Manager — Morning/Night/Study/Workout/Custom routines, progress tracking |
| **6** | **Statistics & Progress** | Statistics Screen — daily/weekly/monthly productivity, routine consistency charts |
| **7** | **Firebase Auth & Sync (Optional)** | Profile, cloud backup/restore, multi-device sync |
| **8** | **Testing, Bug Fixing, Optimization** | Unit/widget/integration tests, performance profiling, release hardening |

### 16-Screen Scope
1. **Splash Screen**
2. **Onboarding** (3–4 slides)
3. **Login Screen**
4. **Register Screen**
5. **Home Dashboard** — overview, quick actions, today's timeline preview
6. **Daily Schedule** — vertical timeline, current-time indicator, task blocks
7. **Add Task** — form with time, priority, recurrence, reminders, alarm
8. **Task Details** — read-only view, status actions (Complete/Skip/Reschedule)
9. **Routine Manager** — list routines, create/edit, progress rings
10. **Calendar** — tabbed Daily/Weekly/Monthly, task dots, navigation
11. **Reminder Center** — filterable list (Upcoming/Important/Missed/Completed)
12. **Reminder Settings** — default advance times, notification channels, sounds
13. **Alarm Settings** — alarm tones, vibration, exact alarm permission status
14. **Statistics** — productivity %, routine consistency, streak, charts
15. **Profile** — user info, sync status, logout
16. **App Settings** — theme, language, data export/import, about

---

## 7. Critical Alarm/Offline Requirements (Deep Dive)

### 7.1 Alarm Scheduling Flow
```
User creates task with alarm
        │
        ▼
UseCase: schedule_alarm(task)
        │
        ▼
AlarmService.scheduleExactAlarm(
  id: task.alarmId,           // Unique per task (UUID)
  triggerAt: task.startTime,  // Exact timestamp
  payload: { taskId, type }   // For foreground handling
)
        │
        ▼
Persist Alarm model to local DB (Hive)
        │
        ▼
Register BootReceiver to reschedule on reboot
```

### 7.2 Granular Cancellation (Complete Task)
```dart
// UseCase: complete_task(taskId)
Future<void> completeTask(String taskId) async {
  final task = await taskRepo.get(taskId);
  
  // 1. Cancel ONLY this task's alarms/reminders
  if (task.alarmId != null) await alarmService.cancel(task.alarmId!);
  if (task.reminderId != null) await notificationService.cancel(task.reminderId!);
  
  // 2. Update status
  task.status = TaskStatus.completed;
  task.completedAt = DateTime.now();
  await taskRepo.update(task);
  
  // 3. Notify UI (Riverpod)
  ref.invalidate(tasksProvider);
}
```

### 7.3 Reschedule Without Duplicates
```dart
// UseCase: reschedule_task(taskId, newStart, newEnd)
Future<void> rescheduleTask(String taskId, DateTime newStart, DateTime newEnd) async {
  final task = await taskRepo.get(taskId);
  
  // Cancel old alarm/reminder
  if (task.alarmId != null) await alarmService.cancel(task.alarmId!);
  if (task.reminderId != null) await notificationService.cancel(task.reminderId!);
  
  // Schedule new
  final newAlarmId = Uuid().v4();
  final newReminderId = Uuid().v4();
  await alarmService.scheduleExactAlarm(newAlarmId, newStart, payload: {...});
  await notificationService.scheduleReminder(newReminderId, newStart, ...);
  
  // Update task
  task.startTime = newStart;
  task.endTime = newEnd;
  task.alarmId = newAlarmId;
  task.reminderId = newReminderId;
  await taskRepo.update(task);
}
```

### 7.4 Reboot Recovery
- `android_alarm_manager` + `BootReceiver` in `AndroidManifest.xml`
- On `BOOT_COMPLETED`: query all pending alarms from Hive → reschedule via `AlarmService`
- Use `timezone` package to handle DST/timezone shifts

### 7.5 Permission Matrix (Android)
| Permission | When Requested | Fallback |
|------------|----------------|----------|
| `POST_NOTIFICATIONS` | First notification schedule | In-app banner + settings deep-link |
| `SCHEDULE_EXACT_ALARM` | First exact alarm | Use inexact alarms + user education |
| `USE_EXACT_ALARM` (Android 14+) | First exact alarm | Same as above |
| `RECEIVE_BOOT_COMPLETED` | Manifest (auto) | N/A |
| Battery Optimization | Settings screen | Guide user to "Unrestricted" |

---

## 8. Getting Started

### Prerequisites
- Flutter SDK ≥ 3.22 (stable)
- Dart ≥ 3.4
- Android Studio / VS Code
- Android device/emulator (API 24+)

### Setup
```bash
# Clone
git clone <repo-url>
cd day_life

# Install dependencies
flutter pub get

# Generate Hive adapters (run after model changes)
flutter pub run build_runner build --delete-conflicting-outputs

# Run
flutter run
```

### Environment
- **Debug:** `flutter run --flavor dev`
- **Release:** `flutter build apk --release`

---

## 9. Testing Strategy

| Layer | Tool | Coverage Target |
|-------|------|-----------------|
| **Unit** | `flutter_test` + `mockito` | Domain use cases, repositories, services ≥ 90% |
| **Widget** | `flutter_test` | Key screens (Timeline, AddTask, RoutineCard) ≥ 80% |
| **Integration** | `integration_test` | Critical flows: create task → alarm fires → complete → cancel |
| **Alarm/Notification** | Manual + automated (emulator) | Reboot, timezone change, permission denial, battery saver |

### Key Test Scenarios (Alarm Engine)
1. Task created → alarm fires at exact time (foreground/background/killed)
2. Task completed early → only that alarm cancelled
3. Task rescheduled → old alarm cancelled, new one set
4. Device reboot → all pending alarms rescheduled
5. Timezone change → alarms adjust correctly
6. Notification denied → graceful degradation
7. Battery saver on → exact alarms still fire (with permission)
8. Recurring task → instances generated without duplicates

---

## 10. Contributing

1. **Branch:** `feature/<short-description>` or `fix/<issue-id>`
2. **Commits:** Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`)
3. **PR:** Must pass `flutter analyze`, `flutter test`, `flutter format --set-exit-if-changed`
4. **Review:** 1 approval required; UI changes need design review
5. **Merge:** Squash & merge to `main`

---

## 📄 License

Proprietary — DayLife Team. All rights reserved.

---

> **DayLife** — *Plan Your Day. Live Your Life.*
> Built with ❤️ using Flutter.
