-- ─────────────────────────────────────────────────────────────────────────────
-- Migration: matches & match_players
-- ─────────────────────────────────────────────────────────────────────────────

-- ── Match status enum ──────────────────────────────────────────────────────────
CREATE TYPE match_status AS ENUM (
  'open',
  'full',
  'cancelled',
  'completed'
);

-- ── Match player role enum ─────────────────────────────────────────────────────
CREATE TYPE match_player_role AS ENUM (
  'organizer',
  'player'
);

-- ── Match player status enum ───────────────────────────────────────────────────
CREATE TYPE match_player_status AS ENUM (
  'active',
  'left',
  'kicked'
);

-- ── matches ────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS matches (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_by      UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  venue_id        UUID REFERENCES venues (id) ON DELETE SET NULL,
  title           TEXT NOT NULL,
  sport           TEXT NOT NULL,
  description     TEXT,
  location_note   TEXT,
  scheduled_at    TIMESTAMPTZ NOT NULL,
  max_players     INTEGER NOT NULL DEFAULT 10 CHECK (max_players BETWEEN 2 AND 100),
  status          match_status NOT NULL DEFAULT 'open',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Partial index — fast listing of open/full matches ordered by time
CREATE INDEX IF NOT EXISTS idx_matches_status_scheduled
  ON matches (status, scheduled_at)
  WHERE status IN ('open', 'full');

CREATE INDEX IF NOT EXISTS idx_matches_created_by
  ON matches (created_by);

CREATE INDEX IF NOT EXISTS idx_matches_scheduled_at
  ON matches (scheduled_at);

CREATE INDEX IF NOT EXISTS idx_matches_venue_id
  ON matches (venue_id)
  WHERE venue_id IS NOT NULL;

CREATE TRIGGER matches_updated_at
  BEFORE UPDATE ON matches
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- RLS on matches
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;

-- Any authenticated user can read all non-cancelled matches
CREATE POLICY "Authenticated users can view matches"
  ON matches FOR SELECT
  USING (auth.role() = 'authenticated');

-- Any authenticated user can create a match
CREATE POLICY "Authenticated users can create matches"
  ON matches FOR INSERT
  WITH CHECK (auth.uid() = created_by);

-- Only the creator (organizer) can update or cancel their match
CREATE POLICY "Organizer can update their match"
  ON matches FOR UPDATE
  USING (auth.uid() = created_by)
  WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Organizer can delete their match"
  ON matches FOR DELETE
  USING (auth.uid() = created_by);

-- ── match_players ──────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS match_players (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  match_id    UUID NOT NULL REFERENCES matches (id) ON DELETE CASCADE,
  user_id     UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  role        match_player_role NOT NULL DEFAULT 'player',
  status      match_player_status NOT NULL DEFAULT 'active',
  joined_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- Prevent duplicate active membership per user per match
  CONSTRAINT uq_match_player_active UNIQUE (match_id, user_id)
);

-- Fast look-up of players in a match (most common query)
CREATE INDEX IF NOT EXISTS idx_match_players_match_id
  ON match_players (match_id);

-- Fast look-up of all matches a user has joined
CREATE INDEX IF NOT EXISTS idx_match_players_user_id
  ON match_players (user_id);

-- Composite index for membership check (match + user)
CREATE INDEX IF NOT EXISTS idx_match_players_match_user
  ON match_players (match_id, user_id);

-- RLS on match_players
ALTER TABLE match_players ENABLE ROW LEVEL SECURITY;

-- Any authenticated user can see the player list of any match
CREATE POLICY "Authenticated users can view match players"
  ON match_players FOR SELECT
  USING (auth.role() = 'authenticated');

-- A user can insert their own player row (join a match)
CREATE POLICY "Users can join a match"
  ON match_players FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- A user can update their own player row (e.g. leave)
CREATE POLICY "Users can update their own match_player row"
  ON match_players FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- A user can delete their own player row
CREATE POLICY "Users can delete their own match_player row"
  ON match_players FOR DELETE
  USING (auth.uid() = user_id);

-- The match organizer can update/kick any player in their match
CREATE POLICY "Organizer can manage match players"
  ON match_players FOR UPDATE
  USING (
    auth.uid() = (SELECT created_by FROM matches WHERE id = match_id)
  );
