-- ─────────────────────────────────────────────────────────────────────────────
-- Migration: teams & team_members
-- ─────────────────────────────────────────────────────────────────────────────

-- ── Team member role enum ──────────────────────────────────────────────────────
CREATE TYPE team_member_role AS ENUM (
  'captain',
  'member'
);

-- ── Team member status enum ────────────────────────────────────────────────────
CREATE TYPE team_member_status AS ENUM (
  'active',
  'left',
  'kicked'
);

-- ── teams ──────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS teams (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_by      UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  name            TEXT NOT NULL,
  sport           TEXT NOT NULL,
  description     TEXT,
  city            TEXT,
  max_members     INTEGER NOT NULL DEFAULT 15 CHECK (max_members BETWEEN 2 AND 100),
  is_open         BOOLEAN NOT NULL DEFAULT TRUE,   -- FALSE = invite-only
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Fast listing of open teams (most common public query)
CREATE INDEX IF NOT EXISTS idx_teams_sport ON teams (sport);
CREATE INDEX IF NOT EXISTS idx_teams_created_by ON teams (created_by);
CREATE INDEX IF NOT EXISTS idx_teams_is_open ON teams (is_open);
CREATE INDEX IF NOT EXISTS idx_teams_city ON teams (LOWER(city))
  WHERE city IS NOT NULL;

CREATE TRIGGER teams_updated_at
  BEFORE UPDATE ON teams
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- RLS on teams
ALTER TABLE teams ENABLE ROW LEVEL SECURITY;

-- Any authenticated user can read all teams
CREATE POLICY "Authenticated users can view teams"
  ON teams FOR SELECT
  USING (auth.role() = 'authenticated');

-- Any authenticated user can create a team (must be the creator)
CREATE POLICY "Authenticated users can create teams"
  ON teams FOR INSERT
  WITH CHECK (auth.uid() = created_by);

-- Only the creator (captain) can update or delete their team
CREATE POLICY "Captain can update their team"
  ON teams FOR UPDATE
  USING (auth.uid() = created_by)
  WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Captain can delete their team"
  ON teams FOR DELETE
  USING (auth.uid() = created_by);

-- ── team_members ───────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS team_members (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  team_id     UUID NOT NULL REFERENCES teams (id) ON DELETE CASCADE,
  user_id     UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  role        team_member_role NOT NULL DEFAULT 'member',
  status      team_member_status NOT NULL DEFAULT 'active',
  joined_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- One active membership per user per team
  CONSTRAINT uq_team_member UNIQUE (team_id, user_id)
);

-- Fast look-up of members in a team
CREATE INDEX IF NOT EXISTS idx_team_members_team_id
  ON team_members (team_id);

-- Fast look-up of all teams a user has joined
CREATE INDEX IF NOT EXISTS idx_team_members_user_id
  ON team_members (user_id);

-- Composite index for membership check
CREATE INDEX IF NOT EXISTS idx_team_members_team_user
  ON team_members (team_id, user_id);

-- RLS on team_members
ALTER TABLE team_members ENABLE ROW LEVEL SECURITY;

-- Any authenticated user can view the member list of any team
CREATE POLICY "Authenticated users can view team members"
  ON team_members FOR SELECT
  USING (auth.role() = 'authenticated');

-- A user can insert their own member row (join a team)
CREATE POLICY "Users can join a team"
  ON team_members FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- A user can update their own member row (e.g. leave)
CREATE POLICY "Users can update their own team_member row"
  ON team_members FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- A user can delete their own member row
CREATE POLICY "Users can delete their own team_member row"
  ON team_members FOR DELETE
  USING (auth.uid() = user_id);

-- The team captain can manage any member in their team
CREATE POLICY "Captain can manage team members"
  ON team_members FOR UPDATE
  USING (
    auth.uid() = (SELECT created_by FROM teams WHERE id = team_id)
  );
