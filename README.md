# Flutter Starter

A modern, **offline-first Flutter starter template** designed as the mobile sibling to [`angular-starter`](https://github.com/edwinmambo/angular-starter) and [`nestjs-starter`](https://github.com/edwinmambo/nestjs-starter). Built with **Riverpod 3 (codegen)**, **GoRouter**, **Dio + HTTP caching**, **Drift SQLite**, **Secure Storage**, **CachedNetworkImage**, **Freezed**, **Material 3**, **`very_good_analysis`**, **`mocktail`**, **GitHub Actions CI**, and **AI context (`AGENTS.md` + Dart MCP)**.

## Companion Starters

| Role | Repository | Stack |
| :--- | :--- | :--- |
| **Web Frontend** | [`edwinmambo/angular-starter`](https://github.com/edwinmambo/angular-starter) | Angular 22, Signals/Zoneless, Vitest, Yarn 4, SCSS, Stylelint, ESLint, Prettier, AI/MCP |
| **Backend API** | [`edwinmambo/nestjs-starter`](https://github.com/edwinmambo/nestjs-starter) | NestJS 12, Prisma 7, Zod, Swagger (`/docs`), Vitest + SWC, Yarn 4, Docker, CI |
| **Mobile App** *(this repo)* | [`edwinmambo/flutter-starter`](https://github.com/edwinmambo/flutter-starter) | Flutter 3.50, `material_ui`, Riverpod 3, GoRouter, Dio + cache, Drift SQLite, Dart MCP |

---

## 1. Overview & Philosophy

- **Offline-first & fast:** Reactive **Drift SQLite** streams + **Dio** HTTP caching + disk/memory image caching + connectivity awareness.
- **Modern Dart 3 / Riverpod 3:** Codegen `@riverpod` notifiers, sealed error classes, `freezed` immutable models, strict `very_good_analysis` lints.
- **Clean Material 3 UI:** Light, dark, and system theme switching persisted via `SharedPreferencesWithCache`.
- **Lean base, AI-ready:** Ships with `AGENTS.md`, thin editor rules, and **Dart MCP Server** configs — plus drop-in recipes below for **Firebase AI (`firebase_ai` + `flutter_ai_toolkit`)** and **on-device AI (`flutter_gemma`)**.

---

## 2. Core Stack

| Layer | Package(s) |
| :--- | :--- |
| **SDK** | Flutter `3.50.x` · Dart `3.14.x` |
| **State & DI** | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` |
| **Routing** | `go_router` |
| **Networking & Cache** | `dio`, `dio_cache_interceptor` |
| **Local Database** | `drift`, `drift_flutter`, `drift_dev` |
| **Storage** | `flutter_secure_storage`, `shared_preferences` |
| **Images & Connectivity** | `cached_network_image`, `connectivity_plus` |
| **Models & JSON** | `freezed`, `freezed_annotation`, `json_serializable`, `json_annotation` |
| **UI & Linting** | Material 3, `gap`, `very_good_analysis`, `dart format` (`page_width: 100`) |
| **Testing** | `flutter_test`, `mocktail` |

---

## 3. Quick Start ("Use This Template")

1. Click **Use this template** on GitHub to create your repo.
2. Clone, fetch packages, and run code generation:
   ```bash
   git clone git@github.com:<your-user>/<your-app>.git
   cd <your-app>
   flutter pub get
   dart run build_runner build
   ```
3. **Rename checklist:**
   - `pubspec.yaml` → `name` and `description`
   - Package imports (`package:flutter_starter/...`) if changing package name
   - `android/` & `ios/` bundle ID / applicationId (`com.edwinmambo.flutter_starter`)
   - App title in `lib/main.dart` and `lib/features/home/presentation/home_screen.dart`
4. Run on a device/emulator:
   ```bash
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
   ```

---

## 4. Project Structure

```text
flutter-starter/
├── .claude/CLAUDE.md
├── .cursor/
│   ├── mcp.json                     # Dart MCP server
│   └── rules/flutter.mdc
├── .gemini/GEMINI.md
├── .github/
│   ├── copilot-instructions.md
│   └── workflows/ci.yml             # pub get, codegen, format check, analyze, test
├── .vscode/
│   ├── extensions.json
│   └── mcp.json                     # Dart MCP server
├── lib/
│   ├── app/
│   │   ├── router/app_router.dart   # GoRouter provider
│   │   └── theme/app_theme.dart     # Material 3 light/dark themes
│   ├── core/
│   │   ├── database/app_database.dart # Drift SQLite database
│   │   ├── errors/app_failure.dart  # Sealed AppFailure classes
│   │   ├── network/dio_client.dart  # Dio + cache interceptor
│   │   ├── storage/                 # SecureStorage & SharedPreferences providers
│   │   └── utils/connectivity_provider.dart
│   ├── shared/
│   │   └── widgets/offline_banner.dart
│   ├── features/
│   │   ├── home/presentation/home_screen.dart
│   │   └── settings/presentation/   # Theme toggle persisted to SharedPreferences
│   └── main.dart                    # ProviderScope + MaterialApp.router
├── test/widget_test.dart
├── AGENTS.md                        # Single source of truth for AI agents
├── analysis_options.yaml            # very_good_analysis + page_width: 100
└── pubspec.yaml
```

---

## 5. Offline-First & Caching Pattern

- **UI** watches Riverpod providers backed by **Drift `.watch()`** streams (instant offline reads).
- **Repositories** fetch from **Dio** (with `dio_cache_interceptor`) and upsert fresh data into Drift.
- **Images** use `CachedNetworkImage` for memory + disk caching.
- **Secrets/JWTs** live only in `flutter_secure_storage`.
- **Connectivity** is exposed via `isOnlineProvider` and surfaced via `OfflineBanner`.

---

## 6. AI-Ready Workflow

- [`AGENTS.md`](./AGENTS.md) is the **single source of truth** for architecture, Riverpod 3 codegen rules, offline-first conventions, forbidden legacy patterns, and commands.
- `.vscode/mcp.json` and `.cursor/mcp.json` wire the **Dart MCP server** (`dart mcp-server`) for live analyzer diagnostics, widget tree inspection, hot reload, and `pub.dev` lookups.

---

## 7. Essential Commands

```bash
flutter pub get                                            # Install deps
dart run build_runner build   # Codegen
dart format --output=none --set-exit-if-changed lib test   # Format check
flutter analyze                                            # Lint (very_good_analysis)
flutter test                                               # Unit & widget tests
```

---

## 8. How This Template Was Built

1. Created project with `flutter create --org com.edwinmambo --project-name flutter_starter --platforms=android,ios,web`.
2. Added Riverpod 3, GoRouter, Dio + cache interceptor, Drift, Secure Storage, SharedPreferences, CachedNetworkImage, Connectivity Plus, Freezed, JSON Serializable, `gap`, `very_good_analysis`, and `mocktail`.
3. Removed default `flutter_lints` and configured `analysis_options.yaml` (`very_good_analysis`, `page_width: 100`).
4. Built feature-first layout (`lib/app/`, `lib/core/`, `lib/shared/`, `lib/features/`) with Material 3 theming, GoRouter, Drift DB, Dio client, offline banner, and persisted theme settings.
5. Added `AGENTS.md`, thin editor rules, Dart MCP configs, and GitHub Actions CI.

---

## 9. Extending for a Specific App

### Cloud AI (`firebase_ai` + `flutter_ai_toolkit`)
```bash
flutter pub add firebase_core firebase_ai flutter_ai_toolkit
```
- Configure Firebase with `flutterfire configure` and enable **Firebase App Check** (never embed raw API keys in client binaries).
- Serialize chat history into **Drift** so past conversations work offline.

### On-Device Offline AI (`flutter_gemma`)
```bash
flutter pub add flutter_gemma
```
- Use for fully disconnected inference on device CPU/NPU.

### Animations & Loading Polish
```bash
flutter pub add flutter_animate skeletonizer
```

### Connecting to `nestjs-starter`
- Pass your API URL with `--dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1` (Android emulator localhost) or your deployed HTTPS URL.
- Add a Dio auth interceptor reading the JWT from `secureStorageProvider` and mapping NestJS `{ statusCode, error, message, path, timestamp }` errors into `AppFailure`.

### Environment Configs (Flavors)
Use `--dart-define-from-file=.env.dev.json` / `--dart-define-from-file=.env.prod.json` and keep secrets out of Git.

---

## 10. Keeping the Template Up to Date

1. Run `flutter upgrade` and `flutter pub upgrade --major-versions`.
2. Re-run `dart run build_runner build`.
3. Update `AGENTS.md` and this `README.md`.
4. Verify `dart format --output=none --set-exit-if-changed lib test && flutter analyze && flutter test`.
