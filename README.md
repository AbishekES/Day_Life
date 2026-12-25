# DayLife - Daily Life Planner

A fully functional Flutter daily-life planner with offline-first Drift/SQLite, verified screens, and Play Store release readiness.

![DayLife Screenshot](https://img.shields.io/badge/Flutter-3.22+-blue.svg)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)
![Platform: Android](https://img.shields.io/badge/Platform-Android-green.svg)
![Tests: Pass](https://img.shields.io/badge/Tests-Passing-brightgreen.svg)

---

## 📱 V1 – Core Features (Current Release)

DayLife V1 is a fully functional daily-life planner focused on core functionality, reliability, and offline-first operation.

### ✅ V1 Status: **Complete & Published**

| Category | Features |
|----------|----------|
| **Authentication & User Management** | • Email/password authentication<br>• Google & Apple Sign-In<br>• Phone OTP<br>• Guest Mode with editable demo data<br>• Profile management<br>• Secure account isolation |
| **Dashboard** | • Daily overview<br>• Today's tasks<br>• Completed/pending counts<br>• Productivity summary<br>• Upcoming tasks<br>• Routine overview<br>• Quick task creation |
| **Task Management** | • Create/edit/delete tasks<br>• Title, description, scheduling<br>• All-day & flexible tasks<br>• Categories & priorities<br>• Tags & notes<br>• Subtasks<br>• Duplicate, search, filter, sort<br>• Recurring tasks<br>• Archive/restore<br>• **5 statuses**: Upcoming, In Progress, Completed, Missed, Skipped |
| **Timeline** | • Daily/ hourly scheduling<br>• Scheduled task display<br>• Upcoming tracking<br>• Date navigation |
| **Calendar** | • Daily/ weekly/ monthly views<br>• Task indicators<br>• Date selection<br>• View tasks by date |
| **Routines** | • Create/edit routines<br>• Morning/ evening routines<br>• Custom schedules<br>• Completion tracking |
| **Reminders & Notifications** | • Multiple reminders per task<br>• Custom times<br>• Snooze & dismiss<br>• Notification actions<br>• Upcoming/ missed notifications |
| **Alarm System** | • Schedule/recurring alarms<br>• Custom times<br>• Background execution<br>• Reliable scheduling |
| **Statistics** | • Daily/ weekly/ monthly stats<br>• Completion rate<br>• Task history<br>• Basic streak tracking |
| **Settings** | • Theme selection<br>• Notification settings<br>• Alarm settings<br>• Language selection<br>• Week-start preferences<br>• Backup/restore |
| **Language Support** | • English (available)<br>• Malayalam, Hindi, Arabic, German, French (coming soon) |
| **Technical** | • Flutter + Drift/SQLite local DB<br>• Riverpod state management<br>• Clean Architecture<br>• Firebase Auth<br>• Offline-first<br>• Persistent storage<br>• Automated tests<br>• Android release build verified |

### 📊 V1 Analysis & Quality

- `flutter analyze`: **0 errors**, 32 warnings (best-practice only)
- `flutter test`: **All tests passing**
- `flutter build apk --release`: **62.0MB successful**
- GitHub: `https://github.com/AbishekES/Day_Life` (screens branch)

### 🌐 Chrome/Web Limitation

The `external` FFI keyword warnings only appear in **Chrome debug/web mode** — a native FFI limitation for JavaScript environments. The app runs fully on Android devices/emulators.

### 🔐 Supabase Cloud Sync (Optional)

Run with your Supabase keys for cloud sync features:

```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
             --dart-define=SUPABASE_ANON_KEY=sb_publishable_I4tXj_fP17is4y3hZLOQAg_cT-xS7MF
```

Without these credentials, the app runs fully offline (guest mode only) — all features work locally.

### 🔐 Google & Apple Sign-In

The Login and Register screens include **Continue with Google** and **Continue with Apple** (creating an account on first use, signing in afterwards). The app exchanges native provider ID tokens with Supabase; where a native SDK is not available (Apple on Android, Google on web/desktop) it falls back to Supabase's browser OAuth flow with the deep link `com.daylife.app://login-callback`.

1. **Enable the providers in Supabase** → Authentication → Providers:
   - **Google**: paste the Google Cloud OAuth *Web* Client ID and Client Secret.
   - **Apple**: configure the Apple Developer Service ID / Team ID / Key ID / private key (`.p8`). Use the app bundle ID `com.daylife.app` for native iOS/macOS and the Service ID for the browser flow.
2. **Redirect URLs** → Authentication → URL Configuration → Redirect URLs: add `com.daylife.app://login-callback` (needed for the browser fallback).
3. **Google Cloud OAuth clients**:
   - *Web application* client → use its ID as `GOOGLE_SERVER_CLIENT_ID` for Android.
   - *Android* client for package `com.daylife.app` + your signing SHA-1.
   - *iOS* client → use its ID as `GOOGLE_IOS_CLIENT_ID` (and add its reversed client ID URL scheme in `ios/Runner/Info.plist`).
4. **Apple platform**: enable the **Sign in with Apple** capability for the `Runner` target in Xcode.
5. **Build with the Google IDs**:
   ```bash
   flutter build apk --release \
     --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
   ```
   The redirect URL can be overridden with `--dart-define=OAUTH_REDIRECT_URL=...` (also update the Android intent filter / iOS URL scheme to match).

If a provider is not enabled on the Supabase project, tapping its button shows a clear in-app message instead of leaving the app stuck in a browser or account picker.

### 📦 Build & Run

```bash
# Connect Android device via USB with debugging enabled
flutter devices          # Verify device detection
flutter run              # Install and launch

# Or build release APK
flutter build apk --release   # 62.0MB APK

# Chrome web (UI only, shows FFI warnings)
flutter run -d chrome
```

---

## 🚀 V2 – Advanced Features Roadmap

DayLife V2 focuses on intelligent and advanced productivity features, making the app smarter rather than simply adding more basic screens.

### 🎯 V2 Development Strategy

1. **V1 Complete** → Core application, database, security, notifications, alarms, and testing
2. **V1.5** → Smaller improvements post-release
3. **V2** → AI-powered planning, advanced productivity, intelligent scheduling, and cloud capabilities

**Key Principle**: V1 must be genuinely usable before V2 begins.

### 🤖 V2 Feature Categories

| Feature Area | V2 Enhancements |
|--------------|-----------------|
| **AI-Powered Smart Planner** | • AI-assisted daily planning<br>• Intelligent task prioritization<br>• Smart task suggestions<br>• Automatic schedule recommendations<br>• Productivity-based planning |
| **Smart Schedule Management** | • Detect scheduling conflicts<br>• Suggest alternative time slots<br>• Recommend task rescheduling<br>• Auto-adjust schedules with approval<br>• Balance workload throughout day |
| **Advanced Productivity** | • Pomodoro timer<br>• Focus sessions<br>• Break management<br>• Distraction tracking<br>• Focus history<br>• Productivity analysis |
| **Advanced Habit Tracking** | • Custom habit creation<br>• Daily/ weekly tracking<br>• Completion history<br>• Advanced streak tracking<br>• Performance insights |
| **AI Insights & Reports** | • AI-generated productivity insights<br>• Weekly/ monthly reports<br>• Pattern analysis<br>• Personalized improvement suggestions |
| **Advanced Attachments** | • File attachments (images, documents)<br>• Cloud-based storage<br>• Rich media support |
| **Advanced Cloud Synchronization** | • Multi-device sync<br>• Cloud backup<br>• Cross-device data access<br>• Improved account-based sync |
| **Advanced Analytics** | • Detailed dashboards<br>• Long-term trends<br>• Advanced task analytics<br>• Habit/routine comparisons<br>• Personalized recommendations |

### ⚠️ V2 Scope Clarifications

- **NOT included**: AI chatbot,
- **Included**: Simple predefined native TTS announcements without AI assistant
- **Focus**: Making DayLife smarter through intelligent scheduling, productivity insights, and advanced tracking — not conversational AI

### 📈 V1 vs V2 Comparison

| Area | V1 | V2 |
|------|-----|-----|
| **Task Management** | Core features | Advanced intelligence |
| **Calendar** | Daily/Weekly/Monthly | Smart scheduling |
| **Timeline** | Standard | Intelligent adjustment |
| **Routines** | Basic management | Advanced habits |
| **Reminders** | Full core functionality | Smarter suggestions |
| **Alarms** | Reliable native alarms | Advanced automation |
| **Statistics** | Basic analytics | AI insights |
| **AI Planner** | — | Yes |
| **Pomodoro** | — | Yes |
| **Cloud Sync** | Local-first | Advanced multi-device |
| **Attachments** | Limited/deferred | Advanced support |

### 🛠️ V2 Technical Direction

- **AI/ML**: Integrate with on-device ML models or cloud AI services
- **Cloud**: Supabase/ Firebase for multi-device sync
- **Productivity**: Native timer implementations, focus tracking
- **Analytics**: Chart libraries, trend analysis, reporting
- **Cross-platform**: Web and desktop expansions

---

## 📦 Project Structure

```
lib/
├── app.dart                  # Main router & app configuration
├── state/                    # Riverpod providers
├── database/                 # Drift + SQLite layer
├── screens/                  # All 10+ verified screens
│   ├── auth/                 # Login, register, onboarding
│   ├── home/                 # Dashboard & tasks
│   ├── planner/              # Tasks, routines, editors
│   ├── calendar/             # Calendar + event editor
│   ├── reminders/            # Reminder center
│   ├── settings/             # App settings
│   ├── stats/                # Statistics screen
│   ├── timeline/             # Timeline screen
│   └── alarm/                # Alarm overlay
├── widgets/                  # Reusable UI components
├── theme/                    # Theme & colors
└── utils/                    # Date helpers, constants
```

---

## 🧪 Testing & Quality

| Check | Status |
|-------|--------|
| `flutter analyze` | 0 errors, 32 warnings |
| `flutter test` | All passing |
| `flutter build apk --release` | 62.0MB successful |
| GitHub Actions | CI verified |

---

## 📄 License

MIT License - see LICENSE file for details.

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/V2-ai-planner`)
3. Commit your changes (`git commit -m 'Add AI planner feature'`)
4. Push to branch (`git push origin feature/V2-ai-planner`)
5. Open a Pull Request

---

## 📞 Contact & Support

- **GitHub**: [https://github.com/AbishekES/Day_Life](https://github.com/AbishekES/Day_Life)
- **Issues**: Use GitHub Issues for bugs and feature requests
- **Email**: abishekes4@gmail.com

---

*DayLife is under active development. V1 is published and functional. V2 features are planned for future releases following the roadmap above.*