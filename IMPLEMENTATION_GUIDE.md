# DayLife — Supabase → Firebase Auth Migration Guide

This guide drives the step-by-step migration. Execute one phase at a time. After every phase: run `flutter analyze`, `flutter test`, and verify the platform(s) in scope before moving on.

## Baseline (Phase 0) — COMPLETE
- `flutter pub get` — PASS
- `flutter analyze` — PASS (1 warning fixed: unused `supabase_flutter` import removed)
- `flutter test` — PASS (118 tests passed)
- `flutter build apk --debug` — not yet run

## Phase 1 — Firebase Dependencies & Initialization — COMPLETE
- `pubspec.yaml` — added `firebase_core: ^5.1.0`, `firebase_auth: ^7.1.0`, `crypto: ^3.0.7`
- `lib/main.dart` — removed unused `supabase_flutter` import; added try/catch around `Firebase.initializeApp`
- `flutter analyze` — PASS (no issues)

## Firebase Project (already added by user)
- Project: `device-streaming-d8cbbf78` (number `749308270155`)
- `lib/firebase_options.dart` — present: web, android, ios blocks
- `android/app/google-services.json` — present: package `com.daylife.app`
- `firebase.json` — present
- ⚠️ `google-services.json` has `"oauth_client": []` — Google Sign-In on Android may need the web OAuth client added in Firebase Console → Project Settings → Android app.
- Packages NOT yet in `pubspec.yaml`: `firebase_core`, `firebase_auth`, `crypto`

## Phase Order (do not skip)

| Phase | Goal | Key Files |
|-------|------|-----------|
| 0 | Baseline checks | `pubspec.yaml`, `lib/main.dart` |
| 1 | Firebase deps + init | `pubspec.yaml`, `lib/main.dart` |
| 2 | Auth gateway & provider | `lib/state/auth_models.dart` (new), `lib/state/firebase_auth_gateway.dart` (new), `lib/state/auth_gateway.dart`, `lib/state/auth_provider.dart` |
| 3 | Social auth Google + Apple | `lib/state/social_auth_gateway.dart`, `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` |
| 4 | Web database (Drift) | `lib/database/database_manager_web.dart` (new), `web/sqlite3.wasm`, `web/drift_worker.js`, `lib/database/database_manager.dart` |
| 5 | Notifications & alarms | `lib/services/notification_service.dart`, `lib/screens/alarm/alarm_screen.dart`, `lib/state/data_scope.dart` |
| 6 | Responsive shell | `lib/screens/main/main_shell.dart`, `lib/widgets/auth_scaffold.dart`, `web/index.html`, `web/manifest.json` |
| 7 | Tests | `test/support/fake_auth_gateway.dart` → `fake_firebase_auth_gateway.dart`, all auth/social tests |
| 8 | Supabase removal (LAST) | `lib/config/supabase_config.dart`, `lib/services/sync_service.dart`, `pubspec.yaml` |
| 9 | Final verification | Android APK, Chrome web, iOS static review |

## Verification Gates (must pass before next phase)
- `flutter analyze` — zero errors/warnings introduced
- `flutter test` — all tests green
- Platform-specific check for that phase (Android build / Chrome run / iOS static review)

## Do Not
- Do not delete any `daylife_*.db` SQLite files.
- Do not remove Supabase packages until Phase 8 (after Firebase verified).
- Do not commit or push.
- Do not guess Firebase API keys — use `firebase_options.dart` already present.

## Notes
- iOS cannot be built/tested on this Windows machine — static config review only.
- Web data is origin-scoped; use fixed dev port `--web-port=8080` for testing.
- Existing Supabase passwords cannot migrate; users reset/re-register with same email.