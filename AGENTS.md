# AGENTS.md

Single source of truth for AI coding agents working in this Flutter starter repository.
Keep tool-specific rule files (`.gemini/GEMINI.md`, `.claude/CLAUDE.md`, `.github/copilot-instructions.md`, `.cursor/rules/flutter.mdc`) thin and aligned with this file.

## Stack & Versions

- **Flutter / Dart:** Flutter `3.50.x` / Dart `3.14.x`
- **State Management & DI:** **Riverpod 3.x** (`flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`)
- **Routing:** **`go_router`** (declarative, deep-link ready, reactive Riverpod redirects)
- **Networking & Cache:** **`dio`** + **`dio_cache_interceptor`**
- **Offline Database:** **`drift`** (`drift_flutter`, `drift_dev`) — reactive SQLite
- **Storage:** **`flutter_secure_storage`** (tokens/secrets) + **`shared_preferences`** (non-sensitive settings)
- **Image Caching:** **`cached_network_image`**
- **Connectivity:** **`connectivity_plus`**
- **Models & JSON:** **`freezed`** + **`json_serializable`**
- **UI & Theming:** **Material 3** (light/dark themes in `lib/app/theme/`), **`gap`**
- **Linting & Formatting:** **`very_good_analysis`** + `dart format` (`page_width: 100`)
- **Testing:** `flutter_test` + **`mocktail`** + Riverpod `ProviderContainer` overrides

## Project Structure (Feature-First)

```text
lib/
├── app/
│   ├── router/              # GoRouter config & route names
│   ├── theme/               # Material 3 light/dark ThemeData & tokens
│   └── observers/           # Riverpod ProviderObserver
├── core/
│   ├── database/            # Drift AppDatabase singleton & migrations
│   ├── errors/              # Sealed AppFailure / exception mapping
│   ├── network/             # Dio provider, interceptors, HTTP cache config
│   ├── storage/             # SecureStorage & SharedPreferences wrappers
│   └── utils/               # Connectivity provider, constants, formatters
├── shared/
│   ├── widgets/             # Reusable widgets (offline banner, loaders, empty/error states)
│   └── extensions/          # BuildContext / theme / date helpers
├── features/
│   ├── home/                # Sample offline-first feature slice
│   │   ├── data/            # datasources, DTOs, repository impl
│   │   ├── domain/          # entities, repository interfaces
│   │   └── presentation/    # controllers (@riverpod), screens, widgets
│   └── settings/            # Theme persistence example
└── main.dart                # ProviderScope + bootstrap
test/                        # Unit & widget tests mirroring lib/
```

## Architecture & Coding Rules

- **Riverpod codegen only:** Use `@riverpod` annotations (`Notifier` / `AsyncNotifier`). Do **not** use legacy `StateProvider` or `StateNotifier`.
- **Lifecycle safety:** Check `ref.mounted` / `context.mounted` after `await` before updating state or navigating.
- **Exhaustive `AsyncValue`:** Handle `data`, `loading`, and `error` states cleanly in widgets.
- **Offline-first pattern:** UI watches Drift reactive streams (`.watch()`) via Riverpod. Repositories fetch from Dio in background and upsert into Drift. Never let widgets call Dio or Drift directly.
- **Storage safety:** Store tokens and secrets **only** in `flutter_secure_storage`, never in `SharedPreferences`.
- **Immutability:** Use `freezed` + `json_serializable` for DTOs and domain entities.
- **Theme consistency:** Use `Theme.of(context).colorScheme` and `textTheme` — never hardcode magic colors inside feature widgets.
- **Formatting:** Keep `page_width: 100`. Run `dart run build_runner build` after modifying `@riverpod`, `@freezed`, `@JsonSerializable`, or Drift tables.
- **MCP:** Use the Dart MCP server (`.vscode/mcp.json` / `.cursor/mcp.json`) for live analyzer diagnostics, widget inspection, hot reload, and `pub.dev` lookups.

## Commands

```bash
flutter pub get                                            # Install dependencies
dart run build_runner build                                # Run codegen (Riverpod, Freezed, Drift, JSON)
dart format --output=none --set-exit-if-changed .          # Format check
dart format .                                              # Format files
flutter analyze                                            # Static analysis (very_good_analysis)
flutter test                                               # Unit & widget tests
flutter run                                                # Run on connected device/emulator
```

## Do Not Use (Legacy Patterns)

- `StateProvider`, `StateNotifier`, `ChangeNotifier` (use Riverpod 3 `@riverpod` notifiers)
- Storing secrets/tokens in `SharedPreferences`
- Direct `Dio` / `Drift` calls inside widget `build()` methods
- Unchecked `BuildContext` usage across async gaps
- Hardcoded API keys in source code (use `--dart-define-from-file` or Firebase App Check)

## Optional Add-Ons (When Added to a Derived App)

- **Cloud AI (`firebase_ai` + `flutter_ai_toolkit`):** Route Gemini calls through Firebase AI Logic + App Check; serialize chat history into Drift for offline access.
- **On-Device Offline AI (`flutter_gemma`):** Local edge inference when no network is available.
- **Animations (`flutter_animate`, `skeletonizer`):** Keep micro-animations subtle and respectful of reduced-motion settings.
- **Backend pairing (`nestjs-starter`):** Point Dio `baseUrl` at `/api/v1`, attach Bearer token via interceptor, and map NestJS `{ statusCode, error, message, path, timestamp }` errors cleanly into `AppFailure`.
