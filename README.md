# Hazina Mobile (`hazina-mobile`)

Offline-first **Flutter 3.50 + Dart 3.14 + `material_ui` + Riverpod 3 (`@riverpod`) + GoRouter + Dio + Drift SQLite** mobile application for **Hazina** Chamas & SACCOs.

## Android APK Download

- **Direct APK Download (`v1.0.0`):** [hazina-release.apk](https://github.com/edwinmambo/hazina-mobile/releases/latest/download/hazina-release.apk)
- **GitHub Releases:** https://github.com/edwinmambo/hazina-mobile/releases/tag/v1.0.0

## Key Capabilities

- **Instant Offline SQLite Cache (`AppDatabase`):**
  - Caches groups, personal member summaries, 6-month contribution sparklines, member rosters, contributions, and meetings in **Drift SQLite** so screens render immediately with zero network signal.
- **Idempotent Offline Outbox (`PendingSyncOps` + `SyncController`):**
  - Treasurers/Chairs can record cash/manual contributions offline, and Secretaries/Chairs can create meetings, mark member attendance (`PRESENT` / `LATE` / `EXCUSED` / `ABSENT`), and write minutes offline.
  - Every mutation is queued locally with an **RFC-4122 UUID v4 `idempotencyKey`**, surfaced with per-item badges (`Synced` / `Pending` / `Failed`) and a live `OfflineBanner`, and automatically flushed FIFO when `connectivity_plus` detects connectivity.
- **Security & Privacy:**
  - JWT access & refresh tokens stored exclusively in **`flutter_secure_storage`** with automatic `401` token rotation interceptor.
  - One-tap **Privacy Blur** eye toggle (`KES •••,•••.••`) across savings, loans, and contribution feeds.

## Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format lib test
flutter analyze
flutter test
flutter run -d chrome --web-port 8080
```
