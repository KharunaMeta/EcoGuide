-- EcoGuide database schema (PostgreSQL 14+, works on Supabase).
-- Field names in the API are camelCase; columns here are snake_case.
-- Safe to run more than once.

CREATE TABLE IF NOT EXISTS users (
  id                  BIGSERIAL PRIMARY KEY,
  full_name           TEXT        NOT NULL,
  email               TEXT        NOT NULL,
  password_hash       TEXT        NOT NULL,
  avatar_url          TEXT,
  preferred_location  TEXT,
  role                TEXT        NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS users_email_lower_idx ON users (lower(email));

CREATE TABLE IF NOT EXISTS waste_categories (
  id          TEXT PRIMARY KEY,               -- e.g. 'plastic', 'ewaste'
  name        TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  icon_key    TEXT NOT NULL DEFAULT 'general',
  colour_key  TEXT NOT NULL DEFAULT 'grey',
  sort_order  INT  NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS waste_items (
  id                    TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  name                  TEXT   NOT NULL,
  category_id           TEXT   NOT NULL REFERENCES waste_categories(id),
  description           TEXT   NOT NULL DEFAULT '',
  image_url             TEXT,
  disposal_status       TEXT   NOT NULL DEFAULT 'general'
                        CHECK (disposal_status IN ('recyclable', 'conditional', 'special_handling', 'compostable', 'general')),
  disposal_instructions TEXT[] NOT NULL DEFAULT '{}',
  preparation_steps     TEXT[] NOT NULL DEFAULT '{}',
  warnings              TEXT[] NOT NULL DEFAULT '{}',
  source                TEXT,
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS waste_items_category_idx ON waste_items (category_id);

CREATE TABLE IF NOT EXISTS recycling_centres (
  id                     TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  name                   TEXT             NOT NULL,
  address                TEXT             NOT NULL DEFAULT '',
  latitude               DOUBLE PRECISION NOT NULL CHECK (latitude BETWEEN -90 AND 90),
  longitude              DOUBLE PRECISION NOT NULL CHECK (longitude BETWEEN -180 AND 180),
  accepted_category_ids  TEXT[]           NOT NULL DEFAULT '{}',
  operating_hours        TEXT             NOT NULL DEFAULT 'Hours not available',
  contact_number         TEXT,
  description            TEXT             NOT NULL DEFAULT '',
  is_demo                BOOLEAN          NOT NULL DEFAULT false,
  updated_at             TIMESTAMPTZ      NOT NULL DEFAULT now()
);

-- Recycling campaigns shown on the map (e.g. a weekend e-waste drive).
CREATE TABLE IF NOT EXISTS campaigns (
  id                     TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  title                  TEXT             NOT NULL,
  description            TEXT             NOT NULL DEFAULT '',
  organiser              TEXT             NOT NULL DEFAULT '',
  location_name          TEXT             NOT NULL,
  latitude               DOUBLE PRECISION NOT NULL CHECK (latitude BETWEEN -90 AND 90),
  longitude              DOUBLE PRECISION NOT NULL CHECK (longitude BETWEEN -180 AND 180),
  starts_at              TIMESTAMPTZ      NOT NULL,
  ends_at                TIMESTAMPTZ      NOT NULL,
  accepted_category_ids  TEXT[]           NOT NULL DEFAULT '{}',
  contact_number         TEXT,
  is_demo                BOOLEAN          NOT NULL DEFAULT false,
  upcoming_notified_at   TIMESTAMPTZ,                 -- set once "coming soon" has been sent
  started_notified_at    TIMESTAMPTZ,                 -- set once "happening now" has been sent
  created_at             TIMESTAMPTZ      NOT NULL DEFAULT now(),
  updated_at             TIMESTAMPTZ      NOT NULL DEFAULT now(),
  CHECK (ends_at > starts_at)
);
CREATE INDEX IF NOT EXISTS campaigns_dates_idx ON campaigns (ends_at, starts_at);

-- Report ids start at 1001 so references look like "ECO-1001".
CREATE SEQUENCE IF NOT EXISTS reports_id_seq START 1001;
CREATE TABLE IF NOT EXISTS reports (
  id                   BIGINT PRIMARY KEY DEFAULT nextval('reports_id_seq'),
  user_id              BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  category             TEXT   NOT NULL
                       CHECK (category IN ('illegal_dumping', 'overflowing_bin', 'incorrect_centre_info', 'other')),
  description          TEXT   NOT NULL,
  image_url            TEXT,
  latitude             DOUBLE PRECISION,
  longitude            DOUBLE PRECISION,
  location_description TEXT   NOT NULL DEFAULT '',
  status               TEXT   NOT NULL DEFAULT 'submitted'
                       CHECK (status IN ('submitted', 'under_review', 'approved', 'rejected')),
  admin_response       TEXT,
  created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);
ALTER SEQUENCE reports_id_seq OWNED BY reports.id;
CREATE INDEX IF NOT EXISTS reports_user_idx ON reports (user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS notifications (
  id                BIGSERIAL PRIMARY KEY,
  user_id           BIGINT  NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title             TEXT    NOT NULL,
  message           TEXT    NOT NULL,
  type              TEXT    NOT NULL DEFAULT 'announcement'
                    CHECK (type IN ('collection_reminder', 'report_update', 'announcement', 'campaign')),
  is_read           BOOLEAN NOT NULL DEFAULT false,
  related_entity_id TEXT,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Databases created before campaigns existed: allow the new notification type.
ALTER TABLE notifications DROP CONSTRAINT IF EXISTS notifications_type_check;
ALTER TABLE notifications ADD CONSTRAINT notifications_type_check
  CHECK (type IN ('collection_reminder', 'report_update', 'announcement', 'campaign'));
CREATE INDEX IF NOT EXISTS notifications_user_idx ON notifications (user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS collection_schedules (
  id            BIGSERIAL PRIMARY KEY,
  title         TEXT        NOT NULL,
  scheduled_at  TIMESTAMPTZ NOT NULL,
  category      TEXT        NOT NULL DEFAULT 'General',
  location      TEXT,
  source        TEXT        NOT NULL DEFAULT 'official' CHECK (source IN ('official', 'demo')),
  notified_at   TIMESTAMPTZ,                    -- set once the reminder push has been sent
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS recycling_activities (
  id             BIGSERIAL PRIMARY KEY,
  user_id        BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  waste_item_id  TEXT   NOT NULL REFERENCES waste_items(id) ON DELETE CASCADE,
  activity_type  TEXT   NOT NULL CHECK (activity_type IN ('scanned', 'confirmed_recycling')),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS activities_user_idx ON recycling_activities (user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS scans (
  id                     BIGSERIAL PRIMARY KEY,
  user_id                BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  suggested_item         TEXT   NOT NULL,
  suggested_category     TEXT   NOT NULL,
  matched_waste_item_id  TEXT   REFERENCES waste_items(id) ON DELETE SET NULL,
  confirmation_status    TEXT   NOT NULL DEFAULT 'pending'
                         CHECK (confirmation_status IN ('pending', 'confirmed', 'corrected', 'rejected')),
  created_at             TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Disposal steps written by Gemini for items that are not in waste_items yet (empty when matched).
ALTER TABLE scans ADD COLUMN IF NOT EXISTS ai_disposal_steps TEXT[] NOT NULL DEFAULT '{}';
ALTER TABLE scans ADD COLUMN IF NOT EXISTS ai_warnings       TEXT[] NOT NULL DEFAULT '{}';

-- Firebase Cloud Messaging device tokens (one user can have several devices).
CREATE TABLE IF NOT EXISTS device_tokens (
  token       TEXT PRIMARY KEY,
  user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  platform    TEXT   NOT NULL DEFAULT 'android',
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS tips (
  id    SERIAL PRIMARY KEY,
  title TEXT NOT NULL DEFAULT 'Eco tip',
  body  TEXT NOT NULL UNIQUE
);
