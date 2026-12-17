# EcoGuide — Smart Recycling & Disposal Assistant

*Small steps, greener tomorrow.* A Flutter (Material 3, BLoC/Cubit) mobile frontend for residents and students in Sibu, Sarawak.
**Identify → Understand → Locate → Dispose responsibly.**

> **Status: source complete, not yet compiled.** This code was written in an environment without the Flutter SDK, so
> `flutter pub get`, `flutter analyze` and `flutter test` have **not** been run. Expect to fix a handful of small compile
> or lint issues on first run. See [Known limitations](#known-limitations) and `docs/SCREEN_INVENTORY.md`.

## Quick start (Android Studio / VS Code)

1. Install Flutter ≥ 3.27 (Dart ≥ 3.6) and an Android emulator or device.
2. In this folder generate the Android platform files (this repo ships `lib/`, `test/`, `pubspec.yaml` only):
   ```bash
   flutter create . --project-name ecoguide --org com.ecoguide --platforms android
   ```
   `flutter create` will not overwrite `lib/` or `pubspec.yaml` dependencies you already have; if it touches `pubspec.yaml`,
   keep the dependency list from this repo.
3. Add the Android permissions/settings from [`docs/ANDROID_SETUP.md`](docs/ANDROID_SETUP.md) (camera, location, internet, minSdk).
4. Run:
   ```bash
   flutter pub get
   dart format .
   flutter analyze
   flutter test
   flutter run
   ```

The app starts in **demonstration mode** — no backend, API keys or internet-only services are needed.

**Demo account:** `alex@ecoguide.demo` / `Eco12345` (or register a new demo account; new accounts start with real empty states).

## Switching to the real backend

Everything is wired in one place, `lib/app/dependencies.dart`, controlled by `lib/core/config/app_config.dart`:

```bash
flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

`10.0.2.2` is the Android emulator's alias for your computer's `localhost`. Routes live in `lib/core/config/api_routes.dart`.
Expected JSON, auth rules and open questions: [`docs/BACKEND_INTEGRATION.md`](docs/BACKEND_INTEGRATION.md).

## Architecture

```
lib/
  main.dart
  app/            app.dart (providers, toasts) · router.dart (go_router) · main_shell.dart (5-tab bar) · dependencies.dart (mock ↔ API switch)
  core/
    config/       AppConfig, ApiRoutes
    theme/        eco_colors · eco_tokens (spacing, radii, typography) · eco_theme (Material 3)
    widgets/      reusable Eco* component library, illustrations (CustomPainter), demo map
    network/      ApiClient (Dio + JWT + typed errors) · NetworkInfo · ConnectivityCubit
    storage/      TokenStorage (secure) · CacheDatabase (SQLite) · PrefsStore
    permissions/  PermissionService · LocationService · ImageService
    mock/         MockData (clearly labelled demonstration content)
    utils/        validators, formatters, exceptions, geo, event bus
  features/<feature>/
    data/         typed models + repository interface + Mock*Repository + Api*Repository
    cubit/        Cubit + state (initial / loading / success / empty / error)
    presentation/ screens
```

Feature folders: authentication, onboarding, dashboard, waste_guide, scanner, recycling_centres, reports, notifications,
reminders, profile, history, settings.

**Data flow:** Screen → Cubit → Repository interface → (Mock | Api). Swapping mock for API needs no screen changes.
Repositories announce changes on a small event bus (`AppEvents`), so e.g. submitting a report refreshes My Reports and the Home counters.

**Offline:** `CachedWasteGuideRepository` / `CachedCentreRepository` wrap the remote repository, save successful responses to
SQLite and fall back to them on failure. Home/Guide/Nearby show an offline banner. Settings has a *Simulate offline mode* switch for demos.

## Demonstration vs. real behaviour (important for your report)

| Area | In demo mode |
|---|---|
| Sign-in / registration | Simulated in memory. Not real authentication. Token stored securely but is a placeholder. |
| AI scanner | Mock repository returns a *simulated* suggestion, labelled "Demonstration result". No image analysis, no confidence %. |
| Waste guide, centres, schedules | Illustrative sample content, labelled as unverified. Centre addresses/hours are placeholders. |
| Report review | A simulated status change + notification fires ~12 s after submitting, to show the async notification flow. |
| Map | Stylised "Demo map preview" (no API key). Directions open the real Google Maps URL scheme. |

## Known limitations

- **Not compiled or run** (see status). No screenshots are included because none could be captured from a running app.
- **No `android/` folder** — generate it with `flutter create` (step 2).
- **Google Maps:** a keyless demo map is used. Swap `EcoMapView` for `google_maps_flutter` after adding a key (see backend doc).
- **Camera:** uses the system camera via `image_picker` (no live in-app preview, no flash control from the app).
- **Push/local notifications:** an in-app notification centre and toast pipeline are implemented. Firebase Cloud Messaging and
  `flutter_local_notifications` are **not** integrated yet — hook points are documented in the backend doc.
- **Saved centres** (optional in the brief) and password recovery are not implemented. Password recovery is flagged as a future feature on the login screen.
- **Fonts:** Plus Jakarta Sans and Inter are fetched at runtime by `google_fonts` (cached afterwards). For fully offline first launch, bundle the font files.
- Dependency versions in `pubspec.yaml` were chosen without being resolved; run `flutter pub upgrade` if `pub get` complains.

## Docs

- [`docs/BACKEND_INTEGRATION.md`](docs/BACKEND_INTEGRATION.md) — endpoints, JSON, auth, upload, FCM, Maps, open questions
- [`docs/SCREEN_INVENTORY.md`](docs/SCREEN_INVENTORY.md) — 27 screens, feature checklist, QA checklist
- [`docs/DESIGN_RATIONALE.md`](docs/DESIGN_RATIONALE.md) — text for the technical report
- [`docs/ANDROID_SETUP.md`](docs/ANDROID_SETUP.md) — manifest permissions and Android settings


---
## V2 — "Little Green World" visual redesign (checkpoint 1)

**Status:** checkpoint. Redesigned so far: mascot/illustration system, theme + reusable components, Onboarding (+ splash), Home, Waste Guide, Waste Item header, Scan Result, Nearby Centres (+ illustrated demo map). Remaining screens keep working logic and inherit the new palette/fonts/buttons/cards but are **not yet individually redesigned** — awaiting approval.

- **Mascot:** Sprout, an original orange tabby kitten in a green scout shirt (`assets/illustrations/mascot/`, 11 poses).
- **Art:** 48 original illustrations generated as SVG and rasterised (items, bins, station, icons, markers, home world, onboarding scenes) — about 1 MB total. No external images, no new dependencies.
- **Tokens:** `lib/core/theme/` (`eco_colors`, `eco_tokens`, `eco_assets`); components in `lib/core/widgets/` (`eco_art`, `eco_buttons`, `eco_cards`, `eco_common`).
- **Fonts:** Fredoka + Nunito via `google_fonts` (needs internet on first launch).
- **Preserved:** `android/`, `pubspec.lock`, dependency versions, BLoC/Cubit architecture, repositories, mock data, routing, the `PermissionDeniedException` import fix.
- **Honesty:** Map is an illustrated *demo* map; scan results are simulated and labelled; no fabricated stats.

### Testing status
Flutter SDK was not available where this was produced. `flutter pub get/analyze/test/build` were **not run**. Only scripted static checks ran (imports resolve, brackets balanced, referenced widgets declared and imported, asset files exist). Expect possible compile errors on first build; please send `flutter analyze` output. `docs/previews/` holds asset sheets and an HTML layout mock (not Flutter screenshots).
