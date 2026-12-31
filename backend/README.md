# EcoGuide Backend

REST API for the EcoGuide app — **Node.js + Express**, **PostgreSQL on Supabase**, **JWT** login,
**Firebase Cloud Messaging** push, **Google Gemini** item scanner.

Every endpoint and JSON field matches the Flutter app (`lib/core/config/api_routes.dart` and the
`fromJson()` methods in `lib/features/*/data/`), so the app works against it with no code changes.

```
Flutter app ──HTTP + JWT──▶ this API (Node/Express) ──▶ Supabase (PostgreSQL + Storage)
                                    ├──▶ Gemini (POST /api/scan)
                                    └──▶ Firebase Cloud Messaging (push)
```

---

## 1. Set up the database (Supabase, ~5 min)

1. Create a free project at <https://supabase.com>. Pick the **Singapore** region (closest to Sibu).
   Save the database password.
2. Click **Connect** (top of the dashboard) and copy the **Session pooler** connection string.
   It looks like `postgresql://postgres.abcd:[YOUR-PASSWORD]@aws-0-ap-southeast-1.pooler.supabase.com:5432/postgres`.
   Use the *pooler* one; the "direct connection" often fails on normal home/campus internet.
3. *(Optional, for report photos)* **Storage → New bucket** → name `report-images` → tick **Public**.
   Then **Project Settings → API keys** → copy the project URL and the **service_role** key
   (secret — never put it in the app).

## 2. Run it on your laptop

Needs **Node.js 20+** (`node -v` to check).

```bash
cd ecoguide-backend
npm install
copy .env.example .env        # Mac/Linux: cp .env.example .env
```

Open `.env` and fill in at least `DATABASE_URL` and `JWT_SECRET`
(generate a secret with `node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"`).

```bash
npm run db:setup     # creates tables + starter data + demo accounts (safe to re-run)
npm run dev          # starts the API, restarts when you edit code
```

Check <http://localhost:3000/api/health> → `{"status":"ok","database":"connected",...}`.

**Accounts created by `db:setup`:**

| Who | Email | Password |
|---|---|---|
| Demo user (same as the app's demo login) | `alex@ecoguide.demo` | `Eco12345` |
| Admin (for the web panel) | `admin@ecoguide.demo` | `Admin12345` ← change it |

`npm run db:reset` wipes **all** data and starts fresh.

## 3. Point the Flutter app at it

With the API running, in the EcoGuide app folder:

```bash
flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

`10.0.2.2` is how the Android **emulator** reaches your laptop. On a **real phone** on the same
Wi‑Fi, use your laptop's IP instead (`ipconfig` → IPv4 Address), e.g. `http://192.168.1.23:3000/api`,
and allow Node through Windows Firewall when asked.

## 4. Deploy for the team / demo (Render, free)

1. Push this folder to GitHub (`.env` is git-ignored — keep it that way).
2. <https://render.com> → **New → Web Service** → pick the repo.
   Build command `npm install`, start command `npm start`, health check path `/api/health`.
3. Add the same variables as your `.env` under **Environment**, plus
   `PUBLIC_BASE_URL=https://your-service.onrender.com`.
4. The app then uses `--dart-define=API_BASE_URL=https://your-service.onrender.com/api`.

Free Render services **sleep after ~15 minutes idle** and take about a minute to wake up.
Open `/api/health` a few minutes before presenting.

---

## Endpoints

All paths start with `/api`. 🔒 = needs `Authorization: Bearer <token>`. 👑 = admin only.
Errors always look like `{ "error": "code", "message": "Text to show the user" }`.

### Auth & profile
| Method | Path | Body | Returns |
|---|---|---|---|
| POST | `/auth/register` | `{ fullName, email, password }` | 201 `{ token, user }` · 409 email taken |
| POST | `/auth/login` | `{ email, password }` | `{ token, user }` · 401 wrong details |
| GET 🔒 | `/auth/me` | — | `{ user }` |
| PATCH 🔒 | `/users/me` | `{ fullName?, email?, preferredLocation? }` | `{ user }` |
| GET 👑 | `/users` | — | all users |
| PATCH 👑 | `/users/:id/role` | `{ role: "user"\|"admin" }` | `{ user }` |

**Auto logout:** tokens expire after `JWT_EXPIRES_IN` (default 1 day). An expired/invalid token gets
`401` with **no** `message`, which the app treats as "session expired" and logs the user out.
A wrong password gets `401` **with** a `message`, which the app shows on the login screen.

### Home, guide, centres
| Method | Path | Notes |
|---|---|---|
| GET 🔒 | `/dashboard` | `{ tipTitle, tipBody, itemsScanned, confirmedRecycling, reportsSubmitted, nextReminder }` |
| GET | `/categories` | 9 waste categories |
| GET | `/waste-items` | `?categoryId=plastic` `?q=bottle` |
| GET | `/waste-items/:id` | |
| POST/PATCH/DELETE 👑 | `/waste-items`, `/waste-items/:id` | manage the guide |
| POST 👑 | `/categories` | add a category |
| GET | `/centres` | `?lat=2.29&lng=111.83` adds `distanceKm` and sorts nearest first; also `&radiusKm=5` `&categoryId=ewaste` |
| GET | `/centres/:id` | |
| POST/PATCH/DELETE 👑 | `/centres`, `/centres/:id` | manage centres |
| GET | `/campaigns` | ongoing + upcoming campaigns; `?status=ongoing\|upcoming`, `?all=true` includes ended ones |
| GET | `/campaigns/:id` | |
| POST/PATCH/DELETE 👑 | `/campaigns`, `/campaigns/:id` | `{ title, locationName, latitude, longitude, startsAt, endsAt, description?, organiser?, acceptedCategoryIds?, contactNumber? }` |
| POST 👑 | `/campaigns/:id/notify` | tell every user about it now (demo button) |

### Reports (multipart)
| Method | Path | Notes |
|---|---|---|
| POST 🔒 | `/reports` | form fields `category, description, locationDescription, latitude?, longitude?` + optional file `image` (JPG/PNG/WebP/HEIC, ≤10 MB) |
| GET 🔒 | `/reports/me` | my reports |
| GET 🔒 | `/reports/:id` | owner or admin |
| GET 👑 | `/reports` | all, `?status=submitted` |
| PATCH 👑 | `/reports/:id/status` | `{ status, adminResponse? }` → reporter gets an in-app notification + push |

`category`: `illegal_dumping` · `overflowing_bin` · `incorrect_centre_info` · `other`
`status`: `submitted` · `under_review` · `approved` · `rejected`

### Notifications, reminders, history, scanner
| Method | Path | Notes |
|---|---|---|
| GET 🔒 | `/notifications` | newest first |
| PATCH 🔒 | `/notifications/:id/read` · `/notifications/read-all` | |
| POST 👑 | `/notifications/broadcast` | `{ title, message }` to every user |
| GET | `/schedules` | upcoming collection days (shown as reminders) |
| POST/PATCH/DELETE 👑 | `/schedules`, `/schedules/:id` | `{ title, scheduledDateTime, category?, location? }` |
| POST 👑 | `/schedules/:id/notify` | send that reminder now (demo button) |
| GET/POST 🔒 | `/history` | `{ wasteItemId, activityType: "scanned"\|"confirmed_recycling" }` |
| POST 🔒 | `/scan` | multipart file `image` → `{ identified, suggestedItem, suggestedCategory, matchedWasteItemId, aiDisposalSteps, aiWarnings, ... }` |
| PATCH 🔒 | `/scan/:id` | `{ confirmationStatus: "confirmed" }` or `{ confirmationStatus: "corrected", wasteItemId }` |
| POST/DELETE 🔒 | `/devices` | `{ token, platform? }` — FCM device token |
| GET | `/health` | server + database status |

**Collection-day reminders** are sent automatically: every 15 min the server notifies all users about
collections starting within 24 h (each schedule once). Tune with `REMINDER_CHECK_MINUTES` / `REMINDER_LEAD_HOURS`.

**Campaign notifications** use the same job: every user gets one "coming soon" notification when a campaign
starts within 72 h (`CAMPAIGN_LEAD_HOURS`) and one "happening now" when it begins. Adding a campaign that is
already due notifies straight away. Existing databases: run `npm run db:setup` once to add the table.
The starter data adds a real event, Tzu Chi's monthly Farley collection (2027 dates). Confirm the dates with Tzu Chi Sibu.

---

## Notes for the team

- **Aniq (database):** tables are in `sql/schema.sql`, starter data in `sql/seed.sql`. The seeded
  centres, hours and schedules are the app's **demo** data — replace them with real Sibu data.
- **Chua (AI):** `/scan` sends the photo to Gemini with our category and item lists and maps the
  answer to a known waste item (`src/services/gemini.js`). Set `GEMINI_API_KEY` (Google AI Studio).
  Items that are not in the guide get AI-written steps, which the app shows with a disclaimer.
  Existing databases: run `npm run db:setup` once to add the new `scans` columns.
  The key stays on the server. Without a key the endpoint returns 422 and the app shows
  "Item identification is unavailable".
- **Kharuna (frontend):** for push notifications the app still needs Firebase set up
  (`google-services.json`, `firebase_messaging`) and must call `POST /api/devices` with the FCM token
  after login (and `DELETE /api/devices` on logout) — that route is **not** in `api_routes.dart` yet.
- **Gabriela (map):** `/centres?lat=..&lng=..&radiusKm=..&categoryId=..` does nearest-first search
  and filtering on the server if you want it; the app currently computes distance itself.
- **Admin web panel:** every 👑 route above is ready for it. Log in with the admin account.

## Tests

`npm test` runs 23 end-to-end checks (auth, guide, centres, campaigns, reports with photo upload, notifications,
reminders, history, dashboard, scanner, admin permissions).
**Use a separate test database** — the tests create data and send test reminders to every user.

## Project layout

```
sql/schema.sql, sql/seed.sql      tables + starter data
scripts/db-setup.js               npm run db:setup / db:reset
src/server.js                     starts the API + reminder job
src/app.js                        routes, error handling
src/routes/*.js                   one file per feature
src/services/                     storage (photos), push (FCM), notify, gemini, reminders
src/middleware/                   JWT auth, image upload
src/utils/                        validation, row → JSON mappers, errors
test/api.test.js                  end-to-end tests
test/scan.test.js                 scanner tests (uses a fake Gemini, no key needed)
```
