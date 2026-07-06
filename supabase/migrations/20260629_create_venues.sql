-- ─────────────────────────────────────────────────────────────────────────────
-- Migration: venues, venue_facilities, courts
-- ─────────────────────────────────────────────────────────────────────────────

-- ── Court type enum ───────────────────────────────────────────────────────────
CREATE TYPE court_type AS ENUM (
  'indoor',
  'outdoor',
  'rooftop'
);

-- ── venues ────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS venues (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id       UUID REFERENCES auth.users (id) ON DELETE SET NULL,
  name           TEXT NOT NULL,
  description    TEXT,
  city           TEXT NOT NULL,
  address        TEXT,
  image_url      TEXT,
  rating         NUMERIC(2, 1) NOT NULL DEFAULT 0.0,
  total_reviews  INTEGER NOT NULL DEFAULT 0,
  is_active      BOOLEAN NOT NULL DEFAULT TRUE,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for city-based filtering (case-insensitive search)
CREATE INDEX IF NOT EXISTS idx_venues_city ON venues (LOWER(city));
CREATE INDEX IF NOT EXISTS idx_venues_owner_id ON venues (owner_id);
CREATE INDEX IF NOT EXISTS idx_venues_is_active ON venues (is_active);

CREATE TRIGGER venues_updated_at
  BEFORE UPDATE ON venues
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- RLS on venues
ALTER TABLE venues ENABLE ROW LEVEL SECURITY;

-- Any authenticated user can read active venues
CREATE POLICY "Authenticated users can view active venues"
  ON venues FOR SELECT
  USING (auth.role() = 'authenticated' AND is_active = TRUE);

-- Owners can manage their own venues
CREATE POLICY "Owners can insert their own venues"
  ON venues FOR INSERT
  WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "Owners can update their own venues"
  ON venues FOR UPDATE
  USING (auth.uid() = owner_id)
  WITH CHECK (auth.uid() = owner_id);

-- ── venue_facilities ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS venue_facilities (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id    UUID NOT NULL REFERENCES venues (id) ON DELETE CASCADE,
  name        TEXT NOT NULL,
  icon_name   TEXT NOT NULL DEFAULT 'star',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_venue_facilities_venue_id ON venue_facilities (venue_id);

-- RLS on venue_facilities
ALTER TABLE venue_facilities ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can view facilities"
  ON venue_facilities FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Owners can manage their venue facilities"
  ON venue_facilities FOR INSERT
  WITH CHECK (
    auth.uid() = (SELECT owner_id FROM venues WHERE id = venue_id)
  );

-- ── courts ────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS courts (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id        UUID NOT NULL REFERENCES venues (id) ON DELETE CASCADE,
  name            TEXT NOT NULL,
  sport_type      TEXT NOT NULL,
  court_type      court_type NOT NULL DEFAULT 'indoor',
  price_per_hour  NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
  is_available    BOOLEAN NOT NULL DEFAULT TRUE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_courts_venue_id ON courts (venue_id);

CREATE TRIGGER courts_updated_at
  BEFORE UPDATE ON courts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- RLS on courts
ALTER TABLE courts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can view courts"
  ON courts FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Owners can manage their venue courts"
  ON courts FOR INSERT
  WITH CHECK (
    auth.uid() = (SELECT owner_id FROM venues WHERE id = venue_id)
  );

CREATE POLICY "Owners can update their venue courts"
  ON courts FOR UPDATE
  USING (
    auth.uid() = (SELECT owner_id FROM venues WHERE id = venue_id)
  );
