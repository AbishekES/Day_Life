# DayLife — Plan Your Day. Live Your Life.

> **Version 1.0.0 Specification** · Offline-first personal daily-life management app built with **Flutter & Dart** (Android-first).
> Not just a to-do list — a structured system for planning, executing, and tracking your entire day with reliable local alarms and reminders.

---

## Table of Contents

1. [Project Vision & Core Pillars](#1-project-vision--core-pillars)
2. [Current Repository Status](#2-current-repository-status)
3. [UI Design Direction, Theming & Accessibility](#3-ui-design-direction-theming--accessibility)
4. [V1.0.0 Feature Specification](#4-v100-feature-specification)
5. [Functional Rules & Behavioral Specifications](#5-functional-rules--behavioral-specifications)
6. [V1.5 / V2 Explicit Exclusions](#6-v15--v2-explicit-exclusions)
7. [Authentication, Guest Mode & Route Guards](#7-authentication-guest-mode--route-guards)
8. [Architecture Decisions & Offline-First Storage](#8-architecture-decisions--offline-first-storage)
9. [Architecture & Target Folder Structure](#9-architecture--target-folder-structure)
10. [Tech Stack & Dependencies](#10-tech-stack--dependencies)
11. [Critical Alarm & Notification Engine (Android-First)](#11-critical-alarm--notification-engine-android-first)
12. [Getting Started & Build Configuration](#12-getting-started--build-configuration)
13. [Testing Strategy & Verification](#13-testing-strategy--verification)
14. [Contributing & License](#14-contributing--license)

---

## 1. Project Vision & Core Pillars

DayLife helps users organize their entire day across **three pillars**:

| Pillar | Description |
|--------|-------------|
| **Planning** | Wake-up alarms, routines (Morning, Night, Study, Workout, Custom), daily schedule timeline, calendar views (Day, Week, Month), and rich `DayTask` management with subtasks, categories, and tags. |
| **Execution** | Multiple independent advance reminders per task, standalone/task-specific alarms, snooze/dismiss flows, conflict warnings, and rock-solid background, reboot, and timezone handling. |
| **Tracking** | Task statuses (`Upcoming`, `In Progress`, `Completed`, `Missed`, `Skipped`), archiving, task/routine/reminder/alarm history, Reminder Center, and daily/weekly/monthly progress statistics. |

---

## 2. Current Repository Status

This repository currently implements the **UI shell, navigation, onboarding, Firebase Authentication flows, Guest Mode, and route guards**:

- **Implemented:** Splash & 4-slide Onboarding, Login & Register screens, Firebase Auth controller (Email/Password, Password Reset, Email Verification, Google Sign-In, Sign in with Apple, Phone OTP with Web reCAPTCHA), explicit Guest Mode toggle, `GoRouter` auth guards, responsive shell (`Home`, `Timeline`, `Calendar`, `Stats`, `Planner`, `Settings`) with static preview data, reduced-motion support, `flutter analyze` (0 issues), and 52 passing widget/layout tests.
- **Planned / Not yet implemented:** Domain/data layers, **SQLite** local database & migrations, real task/subtask/category/tag/routine/reminder/alarm CRUD, Android alarm/notification engine & native manifest config, dynamic Light/Dark/System theme switching across planner widgets, system text scaling support, live cross-view state, guest-to-account data migration, and validated backup & restore.

---

## 3. UI Design Direction, Theming & Accessibility

- **Dark-mode-first** aesthetic with crisp dark surfaces and vibrant semantic accents:
  - **Cyan** — active / in-progress
  - **Warm Amber** — upcoming / pending
  - **Soft Green** — completed / success
  - **Soft Purple** — routines / focus blocks
  - **Red/Pink** — missed / overdue
  - **Neutral Gray** — skipped / disabled
- **Theme modes (V1.0.0 target):** Full **Light**, **Dark**, and **System** theme switching persisted locally and respected across all screens (replacing hardcoded dark-only color tokens with `Theme.of(context)` and `DayLifeThemeExtension`).
- **Responsive layout:** Phone, tablet, and landscape layouts (`NavigationBar` on compact widths, `NavigationRail` on wide screens >= 800 px), plus `MediaQuery.disableAnimationsOf(context)` support.
- **Core visual patterns:** Top week date-selector strip, vertical daily timeline with live current-time indicator, routine progress rings, status badges, and clean progress heatmaps/charts.

### App Experience & Accessibility (V1.0.0)
- **First-time dashboard experience:** Dedicated empty-day layout for new accounts/guests with brief guidance and quick-start actions (Create first task, Set up Morning Routine, Configure reminder/alarm permissions).
- **Search empty state:** Clear message when no tasks match the active query or filters, with a one-tap **Clear search & filters** action.
- **Permission onboarding & explanations:** Contextual in-app rationale screens/cards shown *before* triggering OS permission dialogs (Notifications, Exact Alarms, Battery Optimization), explaining what degrades if denied.
- **Actionable error messages:** Every error banner/dialog states *what* failed, *why* (when known), and the concrete *next step* (e.g., retry, open system settings, or restore backup).
- **Offline status indication:** Subtle, non-blocking indicator when offline reassuring users that local planning, routines, reminders, and alarms continue working normally (while auth/account actions require connectivity).
- **Confirmation dialogs for destructive actions:** Required before permanently deleting tasks, deleting a recurring series, deleting categories in use, clearing app data/resetting, or overwriting data during backup restore.
- **Accessibility labels:** Explicit `Semantics` labels, tooltips, and tap targets (>= 48x48 dp) for icon-only buttons, status pills, priority indicators, progress rings, calendar day cells, heatmap tiles, charts, and drag/reorder handles.
- **System text scaling:** Honor the device's system font scale across all screens without clipping or horizontal overflow (replacing the current fixed `TextScaler.linear(1.0)` override in `main.dart` during implementation).

---

## 4. V1.0.0 Feature Specification

### 4.1 Task Management
- **Full CRUD:** create, edit, delete, **duplicate**, and reschedule tasks.
- **Core fields:** title, description, **notes**, **category**, **tags** (multiple), start time, end time, date, priority (`Low`, `Medium`, `High`, `Critical`), recurrence rules (`Daily`, `Weekly`, `Monthly`, `Custom`), and **timestamps** (`createdAt`, `updatedAt`, `completedAt`, `skippedAt`, `rescheduledAt`, `archivedAt`).
- **Subtasks & checklists:** task-specific ordered subtasks with check/uncheck toggles, edit/delete, and live **subtask completion progress** (e.g., `2/4 subtasks` + progress bar).
- **Completion confirmation:** configurable confirmation prompt before marking a task complete (always prompted by default when incomplete subtasks remain, with option to complete anyway or return to checklist).
- **Undo actions:** time-limited **Undo** snackbar (default 5 seconds) for recently **completed** or **deleted** tasks; Undo atomically restores the prior status, timestamps, and pending reminders/alarms.
- **Archive old tasks:** archive completed/skipped/missed or old tasks out of active daily views without deleting history; archived tasks remain searchable in an Archive view, are restorable, and are excluded from active daily lists.
- **Bulk selection & actions:** multi-select mode in task lists to bulk-**complete**, **skip**, **archive**, **move to another date**, or **delete** (with confirmation for destructive actions and granular alarm/reminder reconciliation per task).
- **Custom categories:** create, edit (name, color, icon), and delete custom categories. Deleting a category that has assigned tasks prompts the user to reassign them to another category or `Uncategorized` before removal.
- **Custom tag management:** create, rename, and delete tags across tasks. Deleting a tag removes only the tag association and never deletes associated tasks.
- **Task discovery:** **search** (title, description, notes, category, tags), **filter** (status, priority, category, tag, date range, archived), and **sort** (start time, priority, status, updated time, title).
- **Empty states & guidance:** contextual empty states for empty day, empty archive, empty category/tag filter, and empty search results.
- **Task history:** audit log of task status changes (created, completed, missed, skipped, rescheduled, archived, unarchived, restored).
- **Task attachments (images & documents):** **Deferred to V1.5** — see [Section 6](#6-v15--v2-explicit-exclusions) and [Section 8](#8-architecture-decisions--offline-first-storage).
- **Task statuses:**

| Status | Description |
|--------|-------------|
| `Upcoming` | Scheduled, not yet started (also used for untimed/all-day tasks before completion/deadline) |
| `In Progress` | Currently within active time window (or explicitly started by the user) |
| `Completed` | User marked done (cancels only this task's pending reminders/alarms) |
| `Missed` | Deadline passed without completion (see [Section 5.2](#52-when-a-task-becomes-missed)) |
| `Skipped` | User intentionally skipped (cancels only this task's pending reminders/alarms) |

### 4.2 Schedule Management
- **Task time modes:**
  - **Timed tasks:** explicit start time and end time on a date (or crossing midnight).
  - **All-day tasks:** attached to a calendar date without clock bounds; displayed in a dedicated All-Day strip above the timeline.
  - **Tasks without fixed times (untimed / flexible):** attached to a date (or backlog) without start/end times; displayed in an Unscheduled section and excluded from overlap checks.
- **Tasks crossing midnight:** full support when `endTime` is on `date + 1 day` (e.g., `11:00 PM – 01:00 AM`). Rendered as a split block across both days' timelines, evaluated accurately for duration, conflict checks on both dates, and `Missed` detection using the true end timestamp on `date + 1 day`.
- **Overlap detection & conflict warnings:** detect overlapping **timed** tasks (including midnight-crossing segments) in the same time window, excluding all-day, untimed, archived, cancelled, and skipped tasks. Show a non-blocking warning listing conflicting task(s) with options to **Edit time** or **Save anyway**.
- **Move tasks between dates:** reschedule a task (or bulk selection) to another date from Task Details, Timeline, Calendar, or Bulk Actions while preserving duration (including midnight-crossing span) and atomically rescheduling its reminders/alarms without duplicates.
- **Recurring task editing rules:** editing a recurring task prompts the user to choose scope:
  - **Only this occurrence** (creates a detached/override record for that date).
  - **This and future occurrences** (terminates the old series before this occurrence and starts a new series from this date forward).
  - **Entire recurring series** (updates the base rule and all non-overridden occurrences; prompts whether to keep or reset manual overrides).
- **Recurring task deletion rules:** deleting a recurring task prompts the user to choose the same three scopes:
  - **Only this occurrence** (records a tombstone/exclusion for that date).
  - **This and future occurrences** (truncates the series `endDate` to the prior day and deletes future uncompleted instances/triggers).
  - **Entire recurring series** (deletes series, future instances, and cancels all pending alarms/reminders for the series; preserves past completed/missed history if requested or removes all with confirmation).

### 4.3 Multiple Reminders & Smart Reminder Center
- **Multiple reminders per task** (configurable advance offsets such as 5 / 10 / 15 / 30 / 60 min or custom minutes before start, or a chosen clock time for all-day tasks).
- **Independent scheduling:** every reminder has its own stable ID, OS notification ID, fire time, and status (see [Section 5.4](#54-independent-ids--scheduling-for-multiple-reminders)).
- **Per-reminder & default settings:** **sound**, **vibration**, Android notification channel, and default advance offsets.
- **Actionable triggers:** **snooze** (within V1 snooze limits) and **dismiss** directly from notification actions (even when the app is closed) and from in-app UI.
- **Notification deep-linking:** tapping a notification opens the corresponding task details or target screen (including cold start).
- **Reminder Center:** filterable views for Upcoming, Important, Missed, Snoozed/Dismissed, and Completed **reminder history**.

### 4.4 Alarm Engine & Settings
- Dedicated task-specific and standalone wake-up alarms (separate from reminders).
- Configurable **volume**, **sound/tone**, **duration / auto-silence**, **vibration**, and **repeat days** (Mon–Sun).
- **Alarm history** log (fired, snoozed, dismissed, missed, cancelled, recovered-after-reboot).
- Android exact-alarm & battery-optimization permission status banner with settings deep-link.

### 4.5 Routines, Enhanced Dashboard, Calendar & Statistics
- **Routines:** Morning, Night, Study, Workout, and Custom routines with:
  - Routine **start time** and **end time** (plus active days of week).
  - **Reorder routine steps** (drag-and-drop and accessible move up/down controls).
  - **Edit and delete** individual steps.
  - **Enable or disable** individual steps (disabled steps remain saved for later without affecting today's completion denominator).
  - **Skip** individual steps for the current day (distinct from completed and from disabled).
  - **Routine history** log (daily completion records, skipped steps, timestamps).
  - **Accurate completion percentage** computed strictly from active steps (see [Section 5.7](#57-productivity--routine-completion-percentage-calculation)).
- **Enhanced Home Dashboard:** live greeting, real daily progress summary, interactive quick actions, active routine progress, first-time empty state, and upcoming/overdue task list.
- **Enhanced Calendar:** interactive **Day / Week / Month** tabs, real date navigation, event/task density indicators, all-day row, and recurrence markers.
- **Enhanced Statistics:** real daily/weekly/monthly completion rates, streak tracking, routine consistency heatmaps, and `fl_chart` productivity charts computed from persisted SQLite data.

### 4.6 Profile, Settings, Account Data & Validated Backup / Restore
- **Profile Screen:** account info (Firebase user or Guest Mode state), email verification resend, sign out / exit Guest Mode, active local account scope indicator, and Guest-to-account migration status.
- **Settings Screen:** persisted **Light / Dark / System** theme mode, language placeholder, week start day, default reminder offsets, reminder/alarm sound & vibration defaults, task completion confirmation toggle, permissions diagnostics, and **Local Data Management**:
  - **Local data deletion confirmation** (explicit double-confirm dialog showing counts of items to be removed).
  - **Clear app data / reset option** (wipes the active account's SQLite rows, cancels *all* scheduled reminders/alarms for that scope, resets optional preferences, and returns to a clean state).
- **Guest-to-account migration & account isolation:** preserve guest tasks when registering/logging in (see [Section 5.10](#510-guest-data-migration--account-isolation-rules)) and prevent data mixing when switching accounts.
- **Database migrations:** versioned SQLite schema migrations executed atomically on app version upgrades with automatic pre-migration local backup and safe recovery UI if migration fails.
- **Validated Backup & Restore:** export/import versioned JSON snapshots with schema validation, checksum integrity check, conflict resolution, and automatic rollback if restoration fails (see [Section 5.9](#59-backup-version-compatibility-conflicts--failed-restore-recovery)).

### 4.7 Strict Cross-View Consistency
- All screens (`Home`, `Timeline`, `Calendar`, `Routines`, `Reminder Center`, `Stats`, `Task Details`, `Archive`) **MUST** read from the same **SQLite**-backed repositories and shared Riverpod state.
- Completing, skipping, archiving, editing, duplicating, rescheduling, moving, or deleting a task in any view updates every other view immediately and reconciles pending reminders/alarms atomically.

---

## 5. Functional Rules & Behavioral Specifications

### 5.1 Task Status Transitions

| From \ To | `Upcoming` | `In Progress` | `Completed` | `Missed` | `Skipped` |
|-----------|------------|---------------|-------------|----------|-----------|
| **`Upcoming`** | — | Automatic when `now >= startTime` (timed) or manual Start | Allowed (cancels pending triggers) | Automatic per [5.2](#52-when-a-task-becomes-missed) | Allowed (cancels pending triggers) |
| **`In Progress`** | Rescheduled to future time | — | Allowed (cancels pending triggers) | Automatic per [5.2](#52-when-a-task-becomes-missed) | Allowed (cancels pending triggers) |
| **`Completed`** | Undo / Reopen (future only; reschedules eligible triggers) | Undo / Reopen (if within window) | — | Not automatic (only via manual reopen → past deadline) | Not allowed directly (reopen first) |
| **`Missed`** | Reschedule to future time (schedules new triggers) | Reschedule to current window | Allowed ("Mark done late", records `completedAt`) | — | Allowed ("Dismiss / Skip missed") |
| **`Skipped`** | Undo / Unskip (future only) | Undo / Unskip (if within window) | Allowed (cancels any residual triggers) | Not automatic | — |

- **`Archived`** is a separate boolean flag + `archivedAt` timestamp (not a status enum value), preserving the task's final status (`Completed`, `Missed`, `Skipped`, or `Upcoming`) for history/restore.
- Every transition writes an entry to `task_history` inside the same SQLite transaction and updates `updatedAt`.

### 5.2 When a Task Becomes `Missed`
A task is evaluated for `Missed` on: app launch, app resume, date/timezone change, midnight rollover, and periodic in-app refresh.
- **Timed task (same day):** becomes `Missed` when status is `Upcoming` or `In Progress` and `now > endTime + gracePeriod` (default `gracePeriod = 15 minutes`, configurable `0 / 5 / 15 / 30 min`).
- **Task crossing midnight:** uses the true `endDateTime` on `date + 1 day` (`now > endDateTime + gracePeriod`).
- **All-day task:** becomes `Missed` after `23:59:59` local time on its scheduled date (i.e., at local midnight rollover into the next day) if still `Upcoming` or `In Progress`.
- **Untimed / flexible task:** **does not** automatically become `Missed` at end-of-day unless explicitly assigned a due date; if it has a due date, it becomes `Missed` at local midnight rollover after that date (or optionally offered for "Move to tomorrow").
- **Archived / Skipped / Completed tasks:** never transition to `Missed`.

### 5.3 Recurring Task Instance Generation, Editing & Deletion
- **Model:** a `recurrence_series` row defines the base rule (`DAILY`, `WEEKLY` with weekday mask, `MONTHLY` with day-of-month/last-day fallback, `CUSTOM` interval, `startDate`, optional `endDate`, optional `occurrenceCount`). Individual materializations reference `(seriesId, occurrenceDate)` with a `UNIQUE` constraint to guarantee zero duplicate instances.
- **Generation horizon:** materialize concrete occurrences inside a rolling window (e.g., `today - 7 days` through `today + 30 days`) and lazily materialize additional dates when browsing further in Calendar.
- **Exceptions & overrides:**
  - *Only this occurrence* edit → stores an override row for `(seriesId, occurrenceDate)` with `isException = true`.
  - *Only this occurrence* delete → stores a tombstone row (`isDeleted = true`) for `(seriesId, occurrenceDate)` and cancels only that occurrence's triggers.
  - *This and future occurrences* edit/delete → sets the original series' `endDate` to `occurrenceDate - 1 day` and (for edits) creates a new series starting on `occurrenceDate`; deletes/cancels pending triggers for superseded future occurrences.
  - *Entire series* edit/delete → updates/deletes the series row, cancels pending triggers for all future occurrences, and reconciles non-overridden occurrences atomically.
- **DST / timezone safety:** recurrence times are stored as wall-clock local time `(hour, minute)` + `occurrenceDate` and resolved into exact `TZDateTime` instants when scheduling; nonexistent DST times shift forward to the next valid local instant, and ambiguous fall-back times fire once on the first occurrence.

### 5.4 Independent IDs & Scheduling for Multiple Reminders
- Each reminder record has:
  - `id` (UUID v4 string, primary key in SQLite)
  - `taskId` (foreign key to `tasks.id`)
  - `osNotificationId` (deterministic positive 31-bit integer derived from a persistent SQLite sequence table or collision-checked hash of `id` — **never** reusing `taskId`'s ID and never truncating timestamps)
  - `triggerAt` (UTC epoch ms + original local wall-clock metadata)
  - `offsetMinutes` (nullable if custom clock time)
  - `snoozeCount` (integer, starts at `0`)
  - `status` (`scheduled`, `fired`, `snoozed`, `dismissed`, `cancelled`, `missed`)
- Updating or deleting a single reminder cancels **only** that reminder's `osNotificationId` without affecting sibling reminders or the task's alarm.
- A task's **Alarm** uses its own separate `alarmId` (UUID) and `osAlarmId` (separate integer ID space / table) so reminders and alarms never collide.
- Before scheduling any trigger, existing `osNotificationId` / `osAlarmId` entries are cancelled first to guarantee idempotency.

### 5.5 Snooze Limits & Behavior
- **Default snooze durations:** `5 min`, `10 min`, `15 min`, or `30 min` (user-configurable default; quick picker available in-app).
- **Maximum snooze count:** default **3 snoozes** per reminder/alarm occurrence (configurable `1–5` or unlimited for standalone wake-up alarms; task reminders capped at `3` by default to prevent infinite deferral).
- **When snoozed:**
  - Increments `snoozeCount` and records a `snoozed` history event.
  - Cancels the current active notification/ringing instance and schedules a follow-up trigger at `now + snoozeDuration` using the same trigger identity (preventing duplicate alerts).
- **When max snooze count is reached:** the **Snooze** action is disabled/hidden in the notification, leaving only **Dismiss** (and **Mark Complete** for task reminders). Dismissing records `dismissed` in history; ignoring past auto-silence records `missed`.
- **Automatic snooze cancellation:** completing, skipping, archiving, deleting, or rescheduling the parent task cancels any active snoozed reminder/alarm for that task immediately.

### 5.6 Exact Alarm vs. Fallback Behavior

| Mode | Condition | Mechanism | User-Visible Behavior |
|------|-----------|-----------|----------------------|
| **Exact Mode** | Android exact alarm permission granted (`SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`) | Exact alarm (`setAlarmClock` for standalone/task alarms; `exactAllowWhileIdle` for precise reminders) | Fires at the exact scheduled minute even in Doze mode. |
| **Inexact Fallback** | Exact alarm permission denied or revoked by user/OS | Inexact scheduling (`inexactAllowWhileIdle`) via `flutter_local_notifications` | Alert may be delayed by OS batching (typically minutes). Persistent non-blocking banner shown on Home, Reminder Center, and Alarm Settings with **Enable Exact Alarms** deep-link. |
| **Notification Denied** | `POST_NOTIFICATIONS` denied (Android 13+) | Persist trigger record in SQLite; skip OS notification post | No system shade alert shown. In-app banner + Reminder Center displays overdue/upcoming items and deep-links to app notification settings. |
| **Revoked Mid-Session** | Exact alarm permission revoked while app is closed | Detected on next launch/resume (`ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED` / check on resume) | Reconciles all pending alarms to fallback mode without crashing, logs status, and surfaces warning banner. |

### 5.7 Productivity & Routine Completion Percentage Calculation
- **Daily / Weekly / Monthly Task Productivity %:**
  - `eligibleTasks = non-archived tasks in period whose status != Skipped`
  - `productivityPct = eligibleTasks.isEmpty ? null : (completedTasks.length / eligibleTasks.length * 100).round()`
  - Display `—` (not `0%` or `100%`) when `eligibleTasks` is empty so rest days/empty days never skew charts.
  - Subtask progress is tracked **inside** each task (`completedSubtasks / totalSubtasks`) and does **not** double-count subtasks as separate tasks in the top-level productivity percentage.
  - All-day and untimed tasks scheduled for the date count as 1 task each once eligible.
- **Routine Completion % (per routine, per day):**
  - `activeSteps = steps where isEnabled == true`
  - `countableSteps = activeSteps where stepStatus != skipped`
  - `routinePct = countableSteps.isEmpty ? (activeSteps.isEmpty ? null : 100) : (completedActiveSteps / countableSteps * 100).round()`
  - Disabled steps are excluded completely; skipped steps do not penalize completion percentage, and remain visibly marked as `Skipped` in routine history.

### 5.8 Streak Continuation, Breaking & Resetting Rules
- **Daily streak qualification:** a local calendar day counts as a **qualified day** if at least 1 eligible task or routine step was scheduled *and* daily productivity % >= `streakThreshold` (default **70%**; configurable in Settings, e.g., `50% / 70% / 80% / 100%`).
- **Continuation:** consecutive qualified days increment `currentStreak` by 1.
- **Breaking:** if a day has eligible tasks/steps and finishes below `streakThreshold` after local midnight rollover, `currentStreak` resets to `0` on the next day.
- **Zero-task / skipped-only days (neutral days):** do **not** increment `currentStreak` and do **not** break an active streak (preserves the streak across intentional rest days).
- **Best streak:** `bestStreak = max(bestStreak, currentStreak)` and never decreases when a current streak breaks (only resets via explicit Clear App Data / Reset Stats).
- **Backfill / late edits:** marking a missed task complete for *yesterday* recomputes yesterday's qualification and streak deterministically from SQLite history (up to a 1-day grace backfill window or full recompute on history change).
- **Timezone changes:** day boundaries are evaluated using the stored `occurrenceDate` (YYYY-MM-DD) of each item, preventing sudden streak loss while traveling across timezones.

### 5.9 Backup Version Compatibility, Conflicts & Failed-Restore Recovery
- **Export format:** UTF-8 JSON envelope containing:
  - `format`: `"daylife_backup"`
  - `schemaVersion`: integer (e.g., `1`)
  - `appVersion`: string (e.g., `"1.0.0"`)
  - `exportedAt`: ISO-8601 UTC timestamp
  - `checksum`: SHA-256 of the canonical `data` payload
  - `data`: tasks, subtasks, recurrence series/exceptions, categories, tags, task-tag mappings, routines, routine steps, reminders, alarms, history logs, and non-sensitive settings.
- **Compatibility rules:**
  - `backup.schemaVersion == currentSchemaVersion` → restore directly after validation.
  - `backup.schemaVersion < currentSchemaVersion` → run sequential in-memory/staged schema upgraders before committing.
  - `backup.schemaVersion > currentSchemaVersion` → **reject cleanly** with an actionable message asking the user to update DayLife before restoring.
  - Invalid JSON, missing required fields, or checksum mismatch → **reject before touching local DB**.
- **Conflict resolution modes (user selects on import):**
  - **Merge (default):** keep both local and imported items; matching UUIDs keep the row with the newer `updatedAt`.
  - **Skip duplicates:** insert only imported records whose UUID does not already exist locally.
  - **Replace all:** requires explicit destructive confirmation; replaces all records inside the active account scope.
- **Failed-restore recovery:**
  1. Snapshot the current SQLite DB to a temporary rollback file before import.
  2. Validate, migrate (if older schema), and apply all changes inside a single SQLite transaction.
  3. On any exception/constraint failure, roll back the transaction (or restore the pre-import snapshot file if needed), leave existing data untouched, preserve existing scheduled alarms, and display an actionable error report.
  4. Only after commit succeeds, cancel stale OS triggers and reschedule all active pending reminders/alarms from the newly committed DB.

### 5.10 Guest Data Migration & Account Isolation Rules
- **Account-scoped partitioning:** every local data row belongs to an explicit `ownerId`:
  - Guest Mode uses a reserved local ID (e.g., `"__guest__"`).
  - Signed-in Firebase users use their immutable Firebase `uid`.
  - All repository queries strictly filter by the active `ownerId` so switching between Account A and Account B **never** mixes tasks, routines, reminders, alarms, or history.
  - On sign-out or account switch, pending OS notifications/alarms for the previous `ownerId` are cancelled and triggers for the newly active `ownerId` are scheduled.
- **Guest → Account migration (on first Register or Sign-In from Guest Mode):**
  - If the `"__guest__"` scope contains local data and the user signs into/registers a Firebase account:
    - **Case A (new/empty local scope for `uid`):** prompt user — **"Keep my Guest data in this account"** (default, atomically rewrites `ownerId` from `"__guest__"` to `uid` and re-verifies scheduled trigger IDs) or **"Start fresh"** (leaves guest data separated or deletes after confirmation).
    - **Case B (`uid` already has local data on this device):** prompt user with explicit options: **Merge Guest data into account**, **Keep account data only (discard Guest data after confirm)**, or **Cancel sign-in**.
  - On completion of migration, the `"__guest__"` session flag is cleared and the migrated data is owned exclusively by `uid`.
  - **Never** migrate data automatically between two distinct Firebase `uid` accounts.

---

## 6. V1.5 / V2 Explicit Exclusions

The following features are **intentionally out of scope for V1.0.0** and deferred to later releases:

- **Task attachments (images & documents)** — deferred to **V1.5** (along with active **Supabase Storage** integration; see [Section 8](#8-architecture-decisions--offline-first-storage)).
- **AI planning** (automated schedule generation, smart rescheduling suggestions, conversational assistants) — V1.5 / V2.
- **Pomodoro / Focus Mode** (focus timers, ambient sounds, session blocking) — V1.5 / V2.
- **Distraction tracking** (app-usage monitoring, screen-time analytics, focus scoring) — V2.

---

## 7. Authentication, Guest Mode & Route Guards

- **Firebase Authentication** (`AuthSessionController` in `lib/core/auth/auth_session_controller.dart`):
  - **Email / Password** sign-in, registration (with display name & email verification), and password reset.
  - **Google Sign-In** (native mobile via `google_sign_in`; popup on web).
  - **Sign in with Apple** (iOS native, web popup, and Android web OAuth via `--dart-define`).
  - **Phone OTP** (native SMS verification; `RecaptchaVerifier` on web).
- **Explicit Guest Mode:**
  - Local, non-synced session stored in `SharedPreferences` (`daylife_guest_session`) backed by the isolated `"__guest__"` local SQLite scope.
  - Controlled at compile time via `--dart-define=DAYLIFE_ENABLE_GUEST_MODE=false` (defaults to `true` in current source; set to `false` to disable Guest Mode in release builds).
- **GoRouter Auth Guards** (`lib/app/router/app_router.dart`):
  - Protected routes: `/home`, `/timeline`, `/calendar`, `/stats`, `/planner`, `/settings` (and future V1 feature routes).
  - Unauthenticated access redirects to `/login?from=<destination>` and returns the user to the intended protected route after sign-in or explicit Guest Mode entry.
  - Authenticated/guest sessions automatically bypass `/login`, `/register`, and `/`.

---

## 8. Architecture Decisions & Offline-First Storage

The following architectural decisions are **locked for V1.0.0**:

| Decision | Chosen Option | Rationale |
|----------|---------------|-----------|
| **Local Database** | **SQLite** *(single local DB)* | DayLife V1 needs relational integrity (tasks ↔ subtasks ↔ categories ↔ tags ↔ reminders ↔ recurrence overrides ↔ history logs), indexed date-range/overlap/search/filter/sort queries, atomic ACID transactions (completion + alarm cancellation + backup restore + account migration), and predictable versioned schema migrations. SQLite handles all of these natively without Hive's key-value limitations or disabled codegen conflicts. |
| **Task Attachments Scope** | **Deferred to V1.5** | Keeps V1.0.0 100% offline-first, fast to ship, and free of upload/sync/quota/orphan-cleanup failure modes. Core scheduling, reminders, and alarms never depend on attachment storage. |
| **Supabase Storage** | **Reserved for V1.5+ attachments only** | Because attachments are deferred to V1.5, active Supabase Storage integration is **not required for V1.0.0**. When attachments ship in V1.5, Supabase Storage will remain strictly decoupled from core scheduling. |
| **Authentication Provider** | **Firebase Authentication** | Standardized identity provider across Email/Password, Google, Apple, and Phone OTP, paired with explicit Guest Mode. |
| **Lightweight Preferences** | **`shared_preferences`** | Only for simple app-level flags (onboarding completed, guest mode flag, persisted `ThemeMode`). |
| **Offline-First & Single Source of Truth** | **SQLite + Riverpod** | Zero network requirement for core planning/execution/tracking. Every screen reads/writes through domain repositories backed by SQLite and reactive Riverpod providers so cross-view state is always consistent. |

*(Optional future cloud backup/sync remains decoupled above the local repository layer and must never block offline execution.)*

---

## 9. Architecture & Target Folder Structure

DayLife follows **Clean Architecture** (Domain → Data → Presentation) with **Repository Pattern**, **Use Cases**, and **Riverpod** reactive state:

```text
day_life/
├── android/                         # Android native config (permissions, exact alarms, boot receiver)
├── ios/                             # iOS native config (GoogleService-Info, Apple Sign-In entitlements)
├── lib/
│   ├── main.dart                    # App entry, initialization, theme mode & router wiring
│   ├── firebase_options.dart        # FlutterFire generated options
│   ├── app/
│   │   ├── constants/               # route_names.dart, app_constants.dart (planned)
│   │   ├── router/                  # app_router.dart (GoRouter + auth guards)
│   │   └── theme/                   # app_colors.dart, app_enums.dart, app_text_styles.dart, app_theme.dart
│   ├── core/
│   │   ├── auth/                    # auth_session_controller.dart
│   │   ├── services/                # onboarding_service.dart (+ planned alarm/notification/db/tz/perm/backup/migration)
│   │   ├── di/                      # Planned service locator (get_it / Riverpod overrides)
│   │   ├── utils/                   # Planned date/time, ID, overlap, recurrence, validation utilities
│   │   └── exceptions/              # Planned typed exceptions
│   ├── data/                        # Planned: SQLite datasources & migrations, DTOs, mappers, repo impls
│   ├── domain/                      # Planned: pure Dart entities, repo interfaces, use cases
│   └── presentation/
│       ├── providers/               # Planned: Riverpod providers/notifiers for live cross-view state
│       ├── screens/
│       │   ├── splash/              # Implemented
│       │   ├── onboarding/          # Implemented (4 slides)
│       │   ├── auth/                # Implemented (login, register, auth_entry_layout)
│       │   ├── home/                # Implemented UI shell (static data)
│       │   ├── timeline/            # Implemented UI shell (static data)
│       │   ├── calendar/            # Implemented UI shell (static data)
│       │   ├── statistics/          # Implemented UI shell (static data)
│       │   ├── planner/             # Implemented routine detail shell (static data)
│       │   ├── settings/            # Implemented UI shell (auth actions wired; prefs static)
│       │   ├── schedule/            # Planned: add/edit task, task details, subtasks, archive, search/filter
│       │   ├── routines/            # Planned: routine manager CRUD, step reorder/skip, routine history
│       │   ├── reminders/           # Planned: reminder center, reminder settings, alarm settings
│       │   └── profile/             # Planned: dedicated profile, account migration, backup/restore screens
│       └── widgets/
│           ├── onboarding/          # Implemented
│           ├── planner/             # Implemented shared UI shell components
│           └── common/              # Planned reusable theme-aware & accessible widgets
├── test/
│   ├── auth_route_guard_test.dart       # Implemented
│   ├── planner_screens_layout_test.dart # Implemented (360x567 to 1024x600)
│   └── widget_test.dart                 # Implemented
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

---

## 10. Tech Stack & Dependencies

| Category | Current Package(s) in `pubspec.yaml` | Target V1.0.0 Status / Notes |
|----------|--------------------------------------|------------------------------|
| **State & Routing** | `flutter_riverpod`, `riverpod_annotation`, `go_router` | `go_router` actively used; `flutter_riverpod` wraps root `ProviderScope`. |
| **Authentication** | `firebase_core`, `firebase_auth`, `firebase_auth_platform_interface`, `google_sign_in`, `sign_in_with_apple`, `crypto` | Actively wired in `AuthSessionController`. |
| **Local Storage** | `shared_preferences`, `path_provider` *(plus unused `hive`, `hive_flutter`)* | **Decision: SQLite** (add `sqflite` or `drift` during implementation; remove unused `hive`/`hive_flutter`). Only `shared_preferences` is currently imported. |
| **Notifications & Alarms** | `flutter_local_notifications`, `android_alarm_manager`, `permission_handler` | **Not yet wired.** Legacy `android_alarm_manager` should be replaced with `android_alarm_manager_plus` during implementation. |
| **Time & Formatting** | `timezone`, `flutter_native_timezone`, `intl` | **Not yet wired.** Legacy `flutter_native_timezone` should be replaced with `flutter_timezone` during implementation. |
| **Charts & UI** | `fl_chart`, `google_fonts`, `cupertino_icons` | `google_fonts` imported; `fl_chart` not yet wired. |
| **DI & Utilities** | `get_it`, `injectable`, `uuid`, `equatable`, `collection` | Declared, not yet wired. |
| **Cloud (Deferred)** | `cloud_firestore`, `supabase_flutter` | Declared, not yet wired. `supabase_flutter` reserved solely for V1.5+ attachments; excluded from V1 core. |
| **Testing & Linting** | `flutter_test`, `mockito`, `integration_test`, `flutter_lints`, `very_good_analysis` | `analysis_options.yaml` currently uses `flutter_lints`. |

---

## 11. Critical Alarm & Notification Engine (Android-First)

| Requirement | Expected V1 Behavior |
|-------------|----------------------|
| **Offline-first** | Core scheduling, reminders, and alarms execute locally with zero internet/Firebase dependency. |
| **Notification tap routing** | Every notification payload encodes `{ route, entityType, entityId, ownerId }`. Tapping routes to the exact task/screen via `GoRouter`, including cold start (safely gated behind auth/owner check). |
| **Closed-app actions** | `Complete`, `Snooze`, and `Dismiss` actions execute via background/top-level callback handlers updating SQLite and cancelling/rescheduling triggers even when the app is terminated. |
| **Duplicate prevention** | Deterministic integer trigger IDs, cancel-before-reschedule semantics, and a dedup check against SQLite trigger status (`fired`/`dismissed`/`cancelled`) prevent duplicate notifications. |
| **Reboot & shutdown recovery** | Manifest `BOOT_COMPLETED` (and `QUICKBOOT_POWERON` where applicable) receiver queries SQLite for pending future triggers and reschedules them; triggers whose window elapsed while the device was off are logged as `missed` (with an optional summary notification) rather than flooding the user with stale alarms, unless within a configurable short recovery window. |
| **Granular cancellation** | Completing, skipping, archiving, or deleting a task cancels **only that task's** reminders/alarms — never others. |
| **Sound & vibration consistency** | One centralized preference source drives channel defaults and per-item overrides; when OS notification channel settings override app preferences (Android 8+), the UI reflects OS precedence and links directly to system channel settings. |
| **Android notification channels** | Separate dedicated channels (e.g., `daylife_reminders_default`, `daylife_reminders_high`, `daylife_alarms_exact`, `daylife_routines`). Because Android 8+ channel sound/vibration/importance cannot be mutated programmatically after creation, changing global channel behavior creates a new versioned channel or directs the user to Android's channel settings. |
| **Timezone & DST changes** | Recompute scheduled `TZDateTime` instants cleanly on timezone/date changes without duplicate or dropped triggers. |
| **Recurring generation** | Materialize recurring occurrences idempotently via `(seriesId, occurrenceDate)` unique constraints. |

### Android-Version-Specific Limitations & Testing Matrix

| Android Version / API | Key Behavior / Limitation | Required Test Coverage |
|-----------------------|---------------------------|------------------------|
| **Android 7.0–10 (API 24–29)** | Notification channels introduced in API 26; exact alarms allowed by default; background limits apply (API 26+). | Channel creation (API 26+), legacy fallback (API 24–25), Doze exact trigger timing. |
| **Android 11 (API 30)** | Stricter background restrictions & auto-reset of unused permissions. | Background/killed action buttons, permission re-check after long inactivity. |
| **Android 12–12L (API 31–32)** | `SCHEDULE_EXACT_ALARM` required for exact alarms; revoking it kills the app process. | Grant/revoke flow, mid-session revocation recovery, fallback to inexact alarms. |
| **Android 13 (API 33)** | Runtime `POST_NOTIFICATIONS` permission required; denied by default. | First-time onboarding prompt, denial fallback banner, deep-link to system settings. |
| **Android 14+ (API 34–36)** | `SCHEDULE_EXACT_ALARM` denied by default for new installs (non-clock apps); `USE_EXACT_ALARM` restricted to eligible alarm/calendar apps; `USE_FULL_SCREEN_INTENT` may require explicit user approval. | Fresh install permission flow, Play policy check (`SCHEDULE_EXACT_ALARM` vs `USE_EXACT_ALARM`), full-screen alarm fallback, force-stop & reboot recovery. |
| **OEM Devices (Xiaomi, Samsung, Oppo, Vivo, OnePlus)** | Aggressive background task killers / Autostart restrictions can suppress alarms even with exact alarm permission. | Real-device test with battery optimization enabled vs unrestricted, reboot test, and clear user guidance link. |

---

## 12. Getting Started & Build Configuration

### Prerequisites
- Flutter SDK compatible with **Dart SDK `^3.13.4`** (see `pubspec.yaml`)
- Android Studio / VS Code with Android SDK (API 24+ recommended)
- FlutterFire CLI (if reconfiguring Firebase for a dedicated project)

### Setup & Run
```bash
# Install dependencies
flutter pub get

# Run in debug mode (Guest Mode enabled by default in current source)
flutter run

# Run with Guest Mode explicitly disabled
flutter run --dart-define=DAYLIFE_ENABLE_GUEST_MODE=false

# Build release APK with Guest Mode disabled
flutter build apk --release --dart-define=DAYLIFE_ENABLE_GUEST_MODE=false
```

### Supported `--dart-define` Flags
| Flag | Purpose |
|------|---------|
| `DAYLIFE_ENABLE_GUEST_MODE` | `true` / `false` toggle controlling Guest Mode availability (currently defaults to `true`). |
| `DAYLIFE_APPLE_SERVICE_ID` | Required for Apple Sign-In on Android. |
| `DAYLIFE_APPLE_REDIRECT_URI` | Required redirect URI for Apple Sign-In on Android. |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_STORAGE_BUCKET` | Web fallback `FirebaseOptions` when running on Web without FlutterFire web options in `firebase_options.dart`. |

---

## 13. Testing Strategy & Verification

```bash
# Static analysis
flutter analyze

# Unit & widget tests
flutter test

# Formatting check
dart format --output=none --set-exit-if-changed lib test
```

| Layer | Tool | Target Scope |
|-------|------|--------------|
| **Unit** | `flutter_test`, `mockito` | Status transitions, `Missed` evaluation (timed/midnight/all-day/untimed), overlap detection, recurrence scopes & DST, independent reminder IDs, snooze limits, productivity % & streak rules, backup schema/conflict/rollback validator, guest migration & account isolation |
| **Widget** | `flutter_test` | Route guards, forms, subtasks, bulk selection, empty states, confirmation dialogs, Light/Dark/System themes, accessibility labels, system text scaling, responsive viewports |
| **Integration** | `integration_test` | End-to-end flows: create task → schedule multiple reminders & alarm → complete/undo/reschedule/delete → verify SQLite persistence & cross-view sync → backup/restore round-trip |
| **Android Manual / Emulator** | Device / Emulator | Closed-app notification actions, notification tap deep links (cold & warm start), exact vs fallback alarms, permission denial/revocation, channel overrides, reboot/shutdown recovery, timezone shifts, OEM battery saver |

---

## 14. Contributing & License

1. **Branch:** `feature/<short-description>` or `fix/<issue-id>`
2. **Commits:** Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`)
3. **Checks:** Pass `flutter analyze`, `flutter test`, and `dart format --output=none --set-exit-if-changed lib test`
4. **License:** Proprietary — DayLife Team. All rights reserved.

> **DayLife** — *Plan Your Day. Live Your Life.*
