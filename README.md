# EcoGuide — Smart Recycling & Disposal Assistant

*Small steps, greener tomorrow.* An Android app (Flutter, Material 3, BLoC/Cubit) that helps residents and students in
Sibu, Sarawak find the right bin and the nearest disposal point for every item.
**Identify → Understand → Locate → Dispose responsibly.**

> **Status:** the app builds and runs on the Android emulator, and the Node.js backend is live on Render with a
> Supabase (PostgreSQL) database. The AI scanner (Gemini), push notifications (Firebase) and real Sibu centre data
> are still to do — see [What's left](#whats-left).

---

## Run the app (most teammates only need this)

1. Install **Flutter ≥ 3.27** and start an Android emulator (or plug in a phone with USB debugging on).
2. In this folder:
   ```bash
   flutter pub get
   flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=https://ecoguide-backend-3pjk.onrender.com/api
   ```
3. Log in with the demo account **`alex@ecoguide.demo` / `Eco12345`**, or register your own.

The backend is on Render's free plan, so it **sleeps after 15 minutes without use**. The first request after that takes
about a minute. Open <https://ecoguide-backend-3pjk.onrender.com/api/health> first and wait for `"status":"ok"`.

**Tip (Android Studio):** Run → Edit Configurations → `main.dart` → *Additional run args*, paste the two
`--dart-define=...` flags once, and the green ▶ button will use the live backend every time.

### Other ways to run

| Mode | Command | When |
|---|---|---|
| Live backend (default for the team) | `flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=https://ecoguide-backend-3pjk.onrender.com/api` | normal testing, demo |
| Backend on your own laptop | start it with `npm run dev` in `backend/`, then `flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=http://10.0.2.2:3000/api` | backend development |
| Offline demo data | `flutter run` (no flags) | UI work without internet; nothing is saved |

`10.0.2.2` is how the Android **emulator** reaches your laptop. A real phone needs your laptop's Wi‑Fi IP instead.

---

## How it fits together

```
Flutter app (lib/)  ──HTTPS + JWT──▶  Node.js API (backend/, hosted on Render, Singapore)
                                          │
                                          ├──▶ Supabase PostgreSQL (Singapore) — users, guide, centres, reports, ...
                                          ├──▶ Supabase Storage — report photos
                                          ├──▶ Google Gemini — AI scanner (not set up yet)
                                          └──▶ Firebase Cloud Messaging — push (not set up yet)
```

```
android/          Android project files
assets/           illustrations (mascot, items, icons, map, scenes)
lib/              Flutter app
  app/            app.dart · router.dart (go_router) · main_shell.dart (5-tab bar) · dependencies.dart (mock ↔ API switch)
  core/           config (AppConfig, ApiRoutes) · theme · widgets · network (Dio + JWT) · storage · permissions · mock · utils
  features/<feature>/
    data/         models + repository interface + Mock*Repository + Api*Repository
    cubit/        Cubit + state (initial / loading / success / empty / error)
    presentation/ screens
backend/          Node.js + Express REST API — setup, endpoints and env vars in backend/README.md
  sql/            database tables (schema.sql) and starter data (seed.sql)
```

Feature folders: authentication, onboarding, dashboard, waste_guide, scanner, recycling_centres, reports, notifications,
reminders, profile, history, settings.

**Data flow:** Screen → Cubit → Repository interface → (Mock | Api). Swapping mock for API needs no screen changes.
**Offline:** the waste guide and centres are cached in SQLite and shown with an offline banner when there's no connection.

---

## Live vs demo behaviour (useful for the report)

| Area | With the live backend | In offline demo mode |
|---|---|---|
| Sign-in / registration | Real accounts in PostgreSQL, bcrypt-hashed passwords, JWT with automatic logout when it expires | Simulated in memory |
| Waste guide, centres, schedules | Served from the database (starter data is still the **demo** content — not verified for Sibu) | Same sample content, built into the app |
| Reports | Saved with photo (Supabase Storage); admins update the status and the reporter gets a notification | Simulated status change after ~12 s |
| Notifications | Stored per user: welcome, report updates, collection-day reminders | Simulated |
| AI scanner | `/api/scan` is ready but needs a Gemini key — until then the app shows "identification unavailable" | Simulated, labelled "Demonstration result" |
| Map | Illustrated demo map (no API key yet); directions open Google Maps | Same |

---

## Team

| Role | Member | Main areas |
|---|---|---|
| Frontend | Kharuna | app UI, home, navigation, profile (`lib/`) |
| Backend | Chyellene | Node.js API, auth, reports, notifications, deployment (`backend/`) |
| Database | Aniq | schema & data (`backend/sql/`), real Sibu centres/schedules, ERD |
| AI & integration | Chua | Gemini scanner (`backend/src/services/gemini.js`), scan → guide mapping |
| Map & testing | Gabriela | Google Maps, nearby centres & filters, testing |

## What's left

- **AI scanner:** add a Gemini API key on the server and test with real photos (Chua).
- **Push notifications:** Firebase in the app + send the device token to `POST /api/devices` (Kharuna + Chyellene).
- **Real data:** replace the demo centres, hours and collection schedules with real Sibu data (Aniq).
- **Google Maps:** replace the illustrated demo map with `google_maps_flutter` (Gabriela).
- **Profile photo:** the camera button on *Edit profile* isn't connected yet (needs an upload endpoint + app wiring).
- **Speech-bubble crash:** `_BubblePainter` in `lib/core/widgets/eco_art.dart` throws `Invalid argument(s): 18.0` on
  short bubbles — cap the corner radius at half the bubble height.
- **Slow first request:** consider raising `receiveTimeout` in `lib/core/config/app_config.dart` from 20 s to 60 s so
  the app waits for Render to wake up.
- **Missing folders:** `docs/` and `test/` were never uploaded to this repo.
- Saved centres and password recovery are not implemented.

## Working on the code

- Work on a branch, open a pull request, and merge into `main`.
- **Never commit secrets.** `backend/.env` is ignored by git — share database and key values privately, not on GitHub.
- Backend changes go live only after they are copied to the deploy repo `Blobby311/ecoguide-backend`, which Render
  watches: `git subtree push --prefix backend backend-deploy main` (ask Chyellene).

---

## Design notes — "Little Green World" (V2 redesign)

Redesigned: mascot/illustration system, theme and reusable components, onboarding and splash, Home, Waste Guide,
waste item header, Scan Result, Nearby Centres (with illustrated demo map). Other screens use the new palette, fonts,
buttons and cards but are not yet individually redesigned.

- **Mascot:** Sprout, an original orange tabby kitten in a green scout shirt (`assets/illustrations/mascot/`, 11 poses).
- **Art:** 48 original illustrations (items, bins, station, icons, markers, home world, onboarding scenes), about 1 MB.
- **Tokens:** `lib/core/theme/` (`eco_colors`, `eco_tokens`, `eco_assets`); components in `lib/core/widgets/`.
- **Fonts:** Fredoka + Nunito via `google_fonts` (downloaded on first launch, so the first run needs internet).
